import React, { useState } from 'react';
import { User, Settings, Bell, Save, Cloud, CloudOff, CheckCircle2, LogOut, Scale, Plus, Trash2, Send } from 'lucide-react';
import { useAppContext } from '../context/AppContext';
import { isFirebaseConfigured } from '../services/firebase';
import { formatBodyweight } from '../utils/format';
import {
  loadReminderSettings,
  saveReminderSettings,
  notificationsSupported,
  getNotificationPermission,
  requestNotificationPermission,
  scheduleDailyReminder,
  cancelReminders,
  showReminderNow,
  type ReminderSettings,
} from '../services/notifications';

interface StatBoxProps {
  label: string;
  name: 'age' | 'height' | 'weight';
  value: number;
  isEditing: boolean;
  onChange: (event: React.ChangeEvent<HTMLInputElement>) => void;
  suffix: string;
}

const Profile: React.FC = () => {
  const { profile, updateProfile, signOut, bodyweightLog, logBodyweight, deleteBodyweightEntry } = useAppContext();
  const [isEditing, setIsEditing] = useState(false);
  const [formData, setFormData] = useState(profile || {
    name: '', age: 0, height: 0, weight: 0, goalWeight: 0, preferredWorkoutTime: '17:00'
  });
  const [accountError, setAccountError] = useState('');
  const [weightInput, setWeightInput] = useState('');
  const [reminder, setReminder] = useState<ReminderSettings>(() => loadReminderSettings());
  const [reminderStatus, setReminderStatus] = useState('');

  if (!profile) return null;

  const calculateBMI = (weight: number, heightCm: number) => {
    const heightM = heightCm / 100;
    return (weight / (heightM * heightM)).toFixed(1);
  };

  const bmi = calculateBMI(profile.weight, profile.height);

  const handleChange = (e: React.ChangeEvent<HTMLInputElement>) => {
    const { name, value } = e.target;
    setFormData(prev => ({
      ...prev,
      [name]: name === 'name' || name === 'preferredWorkoutTime' ? value : Number(value)
    }));
  };

  const handleSave = () => {
    updateProfile(formData);
    setIsEditing(false);
  };

  const handleLogWeight = () => {
    const value = Number(weightInput);
    if (!Number.isFinite(value) || value <= 0) return;
    logBodyweight(value);
    setWeightInput('');
  };

  const handleToggleReminder = async () => {
    if (reminder.enabled) {
      const next = { ...reminder, enabled: false };
      setReminder(next);
      saveReminderSettings(next);
      await cancelReminders();
      setReminderStatus('');
      return;
    }
    const permission = await requestNotificationPermission();
    if (permission !== 'granted') {
      setReminderStatus('Notifications are blocked. Enable them in your browser or device settings to get reminders.');
      return;
    }
    const next = { ...reminder, enabled: true };
    setReminder(next);
    saveReminderSettings(next);
    const scheduled = await scheduleDailyReminder(next.time);
    setReminderStatus(scheduled
      ? `Daily reminder scheduled for ${next.time}.`
      : `Reminder saved for ${next.time}. Install the app (Add to Home Screen) for reliable background delivery.`);
  };

  const handleReminderTimeChange = async (time: string) => {
    const next = { ...reminder, time };
    setReminder(next);
    saveReminderSettings(next);
    if (next.enabled) {
      const scheduled = await scheduleDailyReminder(time);
      setReminderStatus(scheduled
        ? `Daily reminder scheduled for ${time}.`
        : `Reminder saved for ${time}.`);
    }
  };

  const handleTestNotification = async () => {
    const permission = getNotificationPermission() === 'granted'
      ? 'granted'
      : await requestNotificationPermission();
    if (permission !== 'granted') {
      setReminderStatus('Allow notifications first to send a test.');
      return;
    }
    const shown = await showReminderNow('TitanTrack', 'This is how your daily reminder will look.');
    if (!shown) {
      setReminderStatus('Could not show a notification on this device.');
    }
  };

  const recentWeights = [...bodyweightLog].reverse().slice(0, 5);

  const handleSignOut = async () => {
    setAccountError('');
    try {
      await signOut();
    } catch {
      setAccountError('Unable to sign out. Please try again.');
    }
  };

  return (
    <div className="space-y-6 stagger pb-8">
      <header className="flex justify-between items-center">
        <h1 className="font-display text-3xl font-extrabold tracking-tight text-ink uppercase">Profile</h1>
        <div className="flex items-center gap-3">
          {!isEditing ? (
            <button
              onClick={() => setIsEditing(true)}
              className="text-brand text-sm font-semibold hover:underline flex items-center gap-1 cursor-pointer"
            >
              <Settings size={16} /> Edit
            </button>
          ) : (
            <button
              onClick={handleSave}
              className="bg-brand text-on-brand px-4 py-1.5 rounded-lg text-sm font-semibold flex items-center gap-1 cursor-pointer hover:bg-brand-strong transition-colors"
            >
              <Save size={16} /> Save
            </button>
          )}
          <button
            type="button"
            onClick={handleSignOut}
            aria-label="Sign out"
            title="Sign out"
            className="text-muted hover:text-brand p-2 rounded-lg cursor-pointer transition-colors"
          >
            <LogOut size={18} />
          </button>
        </div>
      </header>

      {accountError && <p className="text-sm text-danger" role="alert">{accountError}</p>}

      {/* User Card */}
      <div className="bg-surface border border-line rounded-2xl p-6 flex items-center gap-6 shadow-plate">
        <div className="w-20 h-20 bg-surface-2 rounded-full flex items-center justify-center border-4 border-canvas">
          <User size={40} className="text-muted" />
        </div>
        <div>
          {isEditing ? (
            <input
              type="text"
              name="name"
              value={formData.name}
              onChange={handleChange}
              className="bg-canvas border border-line rounded px-2 py-1 text-ink font-bold text-xl w-full mb-1"
            />
          ) : (
            <h2 className="text-xl font-bold text-ink">{profile.name}</h2>
          )}
          <p className="text-muted text-sm">Member since {new Date().getFullYear()}</p>
        </div>
      </div>

      {/* Stats Grid */}
      <div className="grid grid-cols-2 md:grid-cols-4 gap-4">
        <StatBox label="Age" name="age" value={isEditing ? formData.age : profile.age} isEditing={isEditing} onChange={handleChange} suffix="yrs" />
        <StatBox label="Height" name="height" value={isEditing ? formData.height : profile.height} isEditing={isEditing} onChange={handleChange} suffix="cm" />
        <StatBox label="Weight" name="weight" value={isEditing ? formData.weight : profile.weight} isEditing={isEditing} onChange={handleChange} suffix="kg" />
        <div className="bg-surface border border-line p-4 rounded-2xl flex flex-col justify-center">
          <span className="text-faint text-xs font-semibold uppercase tracking-wider mb-1">BMI</span>
          <span className="font-mono text-2xl font-bold text-brand">{bmi}</span>
        </div>
      </div>

      {/* Body Weight */}
      <div className="bg-surface border border-line rounded-2xl p-5 shadow-plate">
        <h3 className="font-display text-lg font-bold text-ink mb-4 flex items-center gap-2 uppercase tracking-wide">
          <Scale size={20} className="text-brand" /> Body Weight
        </h3>
        <div className="flex items-end gap-3">
          <div className="flex-1">
            <label htmlFor="bw-input" className="text-xs text-muted">Log today&apos;s weight (kg)</label>
            <input
              id="bw-input"
              type="number"
              inputMode="decimal"
              value={weightInput}
              onChange={(e) => setWeightInput(e.target.value)}
              onKeyDown={(e) => { if (e.key === 'Enter') handleLogWeight(); }}
              placeholder={String(profile.weight || '')}
              className="w-full mt-1 bg-canvas border border-line rounded-lg px-3 py-2 text-ink font-mono focus:outline-none focus:border-brand focus:ring-1 focus:ring-brand"
            />
          </div>
          <button
            onClick={handleLogWeight}
            className="bg-brand text-on-brand px-4 py-2 rounded-lg font-semibold flex items-center gap-1 cursor-pointer hover:bg-brand-strong transition-colors"
          >
            <Plus size={16} /> Log
          </button>
        </div>

        {recentWeights.length > 0 ? (
          <ul className="mt-4 divide-y divide-line">
            {recentWeights.map(entry => (
              <li key={entry.id} className="flex items-center justify-between py-2">
                <span className="text-sm text-muted">
                  {new Date(entry.date).toLocaleDateString(undefined, { year: 'numeric', month: 'short', day: 'numeric' })}
                </span>
                <div className="flex items-center gap-3">
                  <span className="font-mono font-bold text-ink">{formatBodyweight(entry.weight)}</span>
                  <button
                    onClick={() => deleteBodyweightEntry(entry.id)}
                    aria-label="Delete weight entry"
                    className="text-faint hover:text-danger cursor-pointer transition-colors"
                  >
                    <Trash2 size={16} />
                  </button>
                </div>
              </li>
            ))}
          </ul>
        ) : (
          <p className="mt-4 text-xs text-muted">No entries yet. Log your weight regularly to see your trend in Analytics.</p>
        )}
      </div>

      {/* Goals & Settings */}
      <div className="space-y-4">
        <div className="bg-surface border border-line rounded-2xl p-5 shadow-plate">
          <h3 className="font-display text-lg font-bold text-ink mb-4 uppercase tracking-wide">Goals</h3>
          <div className="flex justify-between items-center">
            <span className="text-muted">Target Weight</span>
            {isEditing ? (
              <div className="flex items-center gap-2">
                <input
                  type="number"
                  name="goalWeight"
                  value={formData.goalWeight}
                  onChange={handleChange}
                  className="bg-canvas border border-line rounded px-2 py-1 text-ink w-20 text-right"
                />
                <span className="text-muted text-sm">kg</span>
              </div>
            ) : (
              <span className="font-mono font-bold text-ink">{profile.goalWeight} kg</span>
            )}
          </div>

          {/* Progress Bar */}
          {!isEditing && profile.goalWeight && (
            <div className="mt-4">
              <div className="flex justify-between text-xs text-muted mb-1">
                <span>Current: {profile.weight}</span>
                <span>Goal: {profile.goalWeight}</span>
              </div>
              <div className="w-full bg-canvas rounded-full h-2.5 border border-line overflow-hidden">
                <div 
                  className="bg-brand h-2.5 rounded-full" 
                  style={{ 
                    width: `${Math.min(100, Math.max(0, 100 - Math.abs(profile.weight - profile.goalWeight) / profile.weight * 100))}%` 
                  }}
                ></div>
              </div>
            </div>
          )}
        </div>

        {/* Cloud Sync Status */}
        <div className="bg-surface border border-line rounded-2xl p-5 shadow-plate">
          <h3 className="font-display text-lg font-bold text-ink mb-4 flex items-center gap-2 uppercase tracking-wide">
            <Cloud size={20} className="text-brand" /> Cloud Sync
          </h3>
          <div className="flex items-center justify-between">
            <div>
              <p className="text-ink font-medium">Database Connection</p>
              <p className="text-xs text-muted">Back up your workouts to Firestore</p>
            </div>
            <div className="flex items-center gap-2">
              {isFirebaseConfigured ? (
                <span className="text-xs font-semibold px-2.5 py-1 rounded-full bg-ok/10 text-ok flex items-center gap-1 border border-ok/30">
                  <CheckCircle2 size={14} /> Active
                </span>
              ) : (
                <span className="text-xs font-semibold px-2.5 py-1 rounded-full bg-surface-2 text-muted flex items-center gap-1 border border-line">
                  <CloudOff size={14} /> Local Only
                </span>
              )}
            </div>
          </div>
          {!isFirebaseConfigured && (
            <div className="mt-4 p-3 bg-canvas rounded-xl border border-line">
              <p className="text-xs text-muted leading-relaxed">
                Add your Firebase web app settings to <code className="text-brand bg-surface-2 px-1 rounded">frontend/.env.local</code> to enable cloud sync.
              </p>
            </div>
          )}
        </div>

        <div className="bg-surface border border-line rounded-2xl p-5 shadow-plate">
          <h3 className="font-display text-lg font-bold text-ink mb-4 flex items-center gap-2 uppercase tracking-wide">
            <Bell size={20} className="text-brand" /> Reminders
          </h3>

          {!notificationsSupported() ? (
            <p className="text-sm text-muted">
              This browser doesn&apos;t support notifications. Install the app to your home screen to enable daily reminders.
            </p>
          ) : (
            <>
              <div className="flex items-center justify-between mb-4">
                <div>
                  <p className="text-ink font-medium">Daily Reminder</p>
                  <p className="text-xs text-muted">A notification nudging you to train</p>
                </div>
                <label className="relative inline-flex items-center cursor-pointer">
                  <span className="sr-only">Enable daily workout reminder</span>
                  <input
                    type="checkbox"
                    className="sr-only peer"
                    checked={reminder.enabled}
                    onChange={() => { void handleToggleReminder(); }}
                  />
                  <div className="w-11 h-6 bg-canvas peer-focus:outline-none rounded-full peer peer-checked:after:translate-x-full after:content-[''] after:absolute after:top-[2px] after:left-[2px] after:bg-muted after:border-line after:border after:rounded-full after:h-5 after:w-5 after:transition-all peer-checked:bg-brand peer-checked:after:bg-on-brand border border-line"></div>
                </label>
              </div>

              {reminder.enabled && (
                <div className="flex justify-between items-center py-3 border-t border-line">
                  <span className="text-muted">Reminder time</span>
                  <input
                    type="time"
                    value={reminder.time}
                    onChange={(e) => { void handleReminderTimeChange(e.target.value); }}
                    className="bg-canvas border border-line rounded px-2 py-1 text-ink"
                  />
                </div>
              )}

              <button
                onClick={() => { void handleTestNotification(); }}
                className="mt-2 w-full border border-line text-muted hover:text-ink hover:border-brand/40 py-2 rounded-lg text-sm font-semibold flex items-center justify-center gap-2 cursor-pointer transition-colors"
              >
                <Send size={14} /> Send a test notification
              </button>

              {reminderStatus && (
                <p className="mt-3 text-xs text-muted leading-relaxed">{reminderStatus}</p>
              )}
            </>
          )}
        </div>
      </div>
    </div>
  );
};

const StatBox: React.FC<StatBoxProps> = ({ label, name, value, isEditing, onChange, suffix }) => (
  <div className="bg-surface border border-line p-4 rounded-2xl flex flex-col justify-center">
    <span className="text-faint text-xs font-semibold uppercase tracking-wider mb-1">{label}</span>
    {isEditing ? (
      <div className="flex items-center gap-1">
        <input
          type="number"
          name={name}
          value={value}
          onChange={onChange}
          className="bg-canvas border border-line rounded px-1 py-0.5 text-ink font-bold text-lg w-full"
        />
      </div>
    ) : (
      <span className="font-mono text-2xl font-bold text-ink">{value} <span className="text-sm font-normal text-faint">{suffix}</span></span>
    )}
  </div>
);

export default Profile;
