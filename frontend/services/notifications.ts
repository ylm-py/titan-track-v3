// Device-local workout reminders. Settings live in localStorage (notifications are
// tied to a specific device/browser, so they are intentionally not synced to Firestore).

const REMINDER_KEY = 'titantrack-reminder';
const REMINDER_TAG = 'titantrack-daily-reminder';

export interface ReminderSettings {
  enabled: boolean;
  time: string; // HH:mm
}

const defaultSettings: ReminderSettings = { enabled: false, time: '17:00' };

export const loadReminderSettings = (): ReminderSettings => {
  try {
    const raw = localStorage.getItem(REMINDER_KEY);
    if (!raw) return defaultSettings;
    const parsed = JSON.parse(raw) as Partial<ReminderSettings>;
    return {
      enabled: Boolean(parsed.enabled),
      time: typeof parsed.time === 'string' ? parsed.time : defaultSettings.time,
    };
  } catch {
    return defaultSettings;
  }
};

export const saveReminderSettings = (settings: ReminderSettings): void => {
  try {
    localStorage.setItem(REMINDER_KEY, JSON.stringify(settings));
  } catch {
    /* storage blocked — ignore */
  }
};

export const notificationsSupported = (): boolean =>
  typeof window !== 'undefined' && 'Notification' in window && 'serviceWorker' in navigator;

export const getNotificationPermission = (): NotificationPermission =>
  notificationsSupported() ? Notification.permission : 'denied';

export const requestNotificationPermission = async (): Promise<NotificationPermission> => {
  if (!notificationsSupported()) return 'denied';
  return Notification.requestPermission();
};

const getRegistration = async (): Promise<ServiceWorkerRegistration | null> => {
  if (!('serviceWorker' in navigator)) return null;
  try {
    return await navigator.serviceWorker.ready;
  } catch {
    return null;
  }
};

const reminderPayload = {
  body: "Time to train. Open TitanTrack and log today's session.",
  tag: REMINDER_TAG,
  icon: './icon.svg',
  badge: './icon.svg',
};

// Shows a notification immediately (used for the "Send test" button and in-app fallback firing).
export const showReminderNow = async (
  title = 'TitanTrack',
  body = reminderPayload.body,
): Promise<boolean> => {
  if (getNotificationPermission() !== 'granted') return false;
  const registration = await getRegistration();
  try {
    if (registration) {
      await registration.showNotification(title, { ...reminderPayload, body });
    } else {
      new Notification(title, { body, tag: REMINDER_TAG });
    }
    return true;
  } catch {
    return false;
  }
};

const nextOccurrence = (time: string, fromDate = new Date()): Date => {
  const [hours, minutes] = time.split(':').map(Number);
  const next = new Date(fromDate);
  next.setHours(hours || 0, minutes || 0, 0, 0);
  if (next.getTime() <= fromDate.getTime()) {
    next.setDate(next.getDate() + 1);
  }
  return next;
};

// Returns true if the browser could schedule the reminder for background delivery
// (Chromium Notification Triggers). Otherwise the in-app scheduler is the fallback.
const supportsTriggers = (): boolean =>
  typeof window !== 'undefined' &&
  'Notification' in window &&
  'showTrigger' in Notification.prototype &&
  (window as unknown as { TimestampTrigger?: unknown }).TimestampTrigger !== undefined;

export const scheduleDailyReminder = async (time: string): Promise<boolean> => {
  if (getNotificationPermission() !== 'granted') return false;
  const registration = await getRegistration();
  if (!registration) return false;

  await cancelReminders();

  if (!supportsTriggers()) return false;

  const TimestampTrigger = (window as unknown as {
    TimestampTrigger: new (timestamp: number) => unknown;
  }).TimestampTrigger;

  try {
    // Schedule the next 14 days so background reminders keep firing until the app reopens.
    const base = new Date();
    const scheduled = Array.from({ length: 14 }, (_, day) => {
      const when = nextOccurrence(time, new Date(base.getTime() + day * 24 * 60 * 60 * 1000));
      return registration.showNotification('TitanTrack', {
        ...reminderPayload,
        tag: `${REMINDER_TAG}-${day}`,
        showTrigger: new TimestampTrigger(when.getTime()),
      } as NotificationOptions);
    });
    await Promise.all(scheduled);
    return true;
  } catch {
    return false;
  }
};

export const cancelReminders = async (): Promise<void> => {
  const registration = await getRegistration();
  if (!registration) return;
  try {
    const scheduled = await registration.getNotifications({ includeTriggered: false } as GetNotificationOptions);
    scheduled.forEach(notification => notification.close());
  } catch {
    /* getNotifications / triggers unsupported — nothing to cancel */
  }
};

export { nextOccurrence };
