import React, { useState } from 'react';
import { User, Settings, Bell, Save, Cloud, CloudOff, CheckCircle2, LogOut } from 'lucide-react';
import { useAppContext } from '../context/AppContext';
import { isFirebaseConfigured } from '../services/firebase';

interface StatBoxProps {
  label: string;
  name: 'age' | 'height' | 'weight';
  value: number;
  isEditing: boolean;
  onChange: (event: React.ChangeEvent<HTMLInputElement>) => void;
  suffix: string;
}

const Profile: React.FC = () => {
  const { profile, updateProfile, signOut } = useAppContext();
  const [isEditing, setIsEditing] = useState(false);
  const [formData, setFormData] = useState(profile || {
    name: '', age: 0, height: 0, weight: 0, goalWeight: 0, preferredWorkoutTime: '17:00'
  });
  const [notificationEnabled, setNotificationEnabled] = useState(false);
  const [accountError, setAccountError] = useState('');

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
    
    if (notificationEnabled) {
      alert(`Reminder set for ${formData.preferredWorkoutTime} daily! (Simulated)`);
    }
  };

  const handleSignOut = async () => {
    setAccountError('');
    try {
      await signOut();
    } catch {
      setAccountError('Unable to sign out. Please try again.');
    }
  };

  return (
    <div className="space-y-6 animate-in fade-in duration-300 pb-8">
      <header className="flex justify-between items-center">
        <h1 className="text-2xl font-bold text-white">Profile</h1>
        <div className="flex items-center gap-3">
          {!isEditing ? (
            <button
              onClick={() => setIsEditing(true)}
              className="text-brand-light text-sm font-medium hover:underline flex items-center gap-1"
            >
              <Settings size={16} /> Edit
            </button>
          ) : (
            <button
              onClick={handleSave}
              className="bg-brand text-white px-4 py-1.5 rounded-lg text-sm font-medium flex items-center gap-1"
            >
              <Save size={16} /> Save
            </button>
          )}
          <button
            type="button"
            onClick={handleSignOut}
            aria-label="Sign out"
            title="Sign out"
            className="text-slate-400 hover:text-white p-2 rounded-lg"
          >
            <LogOut size={18} />
          </button>
        </div>
      </header>

      {accountError && <p className="text-sm text-red-300" role="alert">{accountError}</p>}

      {/* User Card */}
      <div className="bg-dark-surface border border-dark-border rounded-2xl p-6 flex items-center gap-6">
        <div className="w-20 h-20 bg-slate-700 rounded-full flex items-center justify-center border-4 border-dark-bg">
          <User size={40} className="text-slate-400" />
        </div>
        <div>
          {isEditing ? (
            <input
              type="text"
              name="name"
              value={formData.name}
              onChange={handleChange}
              className="bg-dark-bg border border-dark-border rounded px-2 py-1 text-white font-bold text-xl w-full mb-1"
            />
          ) : (
            <h2 className="text-xl font-bold text-white">{profile.name}</h2>
          )}
          <p className="text-slate-400 text-sm">Member since {new Date().getFullYear()}</p>
        </div>
      </div>

      {/* Stats Grid */}
      <div className="grid grid-cols-2 md:grid-cols-4 gap-4">
        <StatBox label="Age" name="age" value={isEditing ? formData.age : profile.age} isEditing={isEditing} onChange={handleChange} suffix="yrs" />
        <StatBox label="Height" name="height" value={isEditing ? formData.height : profile.height} isEditing={isEditing} onChange={handleChange} suffix="cm" />
        <StatBox label="Weight" name="weight" value={isEditing ? formData.weight : profile.weight} isEditing={isEditing} onChange={handleChange} suffix="kg" />
        <div className="bg-dark-surface border border-dark-border p-4 rounded-2xl flex flex-col justify-center">
          <span className="text-slate-400 text-xs font-medium uppercase tracking-wider mb-1">BMI</span>
          <span className="text-xl font-bold text-brand-light">{bmi}</span>
        </div>
      </div>

      {/* Goals & Settings */}
      <div className="space-y-4">
        <div className="bg-dark-surface border border-dark-border rounded-2xl p-5">
          <h3 className="text-lg font-bold text-white mb-4">Goals</h3>
          <div className="flex justify-between items-center">
            <span className="text-slate-300">Target Weight</span>
            {isEditing ? (
              <div className="flex items-center gap-2">
                <input
                  type="number"
                  name="goalWeight"
                  value={formData.goalWeight}
                  onChange={handleChange}
                  className="bg-dark-bg border border-dark-border rounded px-2 py-1 text-white w-20 text-right"
                />
                <span className="text-slate-400 text-sm">kg</span>
              </div>
            ) : (
              <span className="font-medium text-white">{profile.goalWeight} kg</span>
            )}
          </div>
          
          {/* Progress Bar */}
          {!isEditing && profile.goalWeight && (
            <div className="mt-4">
              <div className="flex justify-between text-xs text-slate-400 mb-1">
                <span>Current: {profile.weight}</span>
                <span>Goal: {profile.goalWeight}</span>
              </div>
              <div className="w-full bg-dark-bg rounded-full h-2.5 border border-dark-border overflow-hidden">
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
        <div className="bg-dark-surface border border-dark-border rounded-2xl p-5">
          <h3 className="text-lg font-bold text-white mb-4 flex items-center gap-2">
            <Cloud size={20} className="text-brand-light" /> Cloud Sync
          </h3>
          <div className="flex items-center justify-between">
            <div>
              <p className="text-white font-medium">Database Connection</p>
              <p className="text-xs text-slate-400">Back up your workouts to Firestore</p>
            </div>
            <div className="flex items-center gap-2">
              {isFirebaseConfigured ? (
                <span className="text-xs font-medium px-2.5 py-1 rounded-full bg-emerald-900/30 text-emerald-400 flex items-center gap-1 border border-emerald-900/50">
                  <CheckCircle2 size={14} /> Active
                </span>
              ) : (
                <span className="text-xs font-medium px-2.5 py-1 rounded-full bg-slate-800 text-slate-400 flex items-center gap-1 border border-dark-border">
                  <CloudOff size={14} /> Local Only
                </span>
              )}
            </div>
          </div>
          {!isFirebaseConfigured && (
            <div className="mt-4 p-3 bg-dark-bg rounded-xl border border-dark-border">
              <p className="text-xs text-slate-400 leading-relaxed">
                Add your Firebase web app settings to <code className="text-brand-light bg-slate-800 px-1 rounded">frontend/.env.local</code> to enable cloud sync.
              </p>
            </div>
          )}
        </div>

        <div className="bg-dark-surface border border-dark-border rounded-2xl p-5">
          <h3 className="text-lg font-bold text-white mb-4 flex items-center gap-2">
            <Bell size={20} className="text-brand-light" /> Notifications
          </h3>
          
          <div className="flex items-center justify-between mb-4">
            <div>
              <p className="text-white font-medium">Daily Reminder</p>
              <p className="text-xs text-slate-400">Get a push notification to workout</p>
            </div>
            <label className="relative inline-flex items-center cursor-pointer">
              <span className="sr-only">Enable daily workout reminder</span>
              <input 
                type="checkbox" 
                className="sr-only peer" 
                checked={notificationEnabled}
                onChange={() => setNotificationEnabled(previous => !previous)}
                disabled={!isEditing}
              />
              <div className="w-11 h-6 bg-dark-bg peer-focus:outline-none rounded-full peer peer-checked:after:translate-x-full peer-checked:after:border-white after:content-[''] after:absolute after:top-[2px] after:left-[2px] after:bg-white after:border-gray-300 after:border after:rounded-full after:h-5 after:w-5 after:transition-all peer-checked:bg-brand border border-dark-border"></div>
            </label>
          </div>

          {notificationEnabled && (
            <div className="flex justify-between items-center pt-4 border-t border-dark-border">
              <span className="text-slate-300">Preferred Time</span>
              {isEditing ? (
                <input
                  type="time"
                  name="preferredWorkoutTime"
                  value={formData.preferredWorkoutTime || '17:00'}
                  onChange={handleChange}
                  className="bg-dark-bg border border-dark-border rounded px-2 py-1 text-white"
                />
              ) : (
                <span className="font-medium text-white">{profile.preferredWorkoutTime || '17:00'}</span>
              )}
            </div>
          )}
        </div>
      </div>
    </div>
  );
};

const StatBox: React.FC<StatBoxProps> = ({ label, name, value, isEditing, onChange, suffix }) => (
  <div className="bg-dark-surface border border-dark-border p-4 rounded-2xl flex flex-col justify-center">
    <span className="text-slate-400 text-xs font-medium uppercase tracking-wider mb-1">{label}</span>
    {isEditing ? (
      <div className="flex items-center gap-1">
        <input
          type="number"
          name={name}
          value={value}
          onChange={onChange}
          className="bg-dark-bg border border-dark-border rounded px-1 py-0.5 text-white font-bold text-lg w-full"
        />
      </div>
    ) : (
      <span className="text-xl font-bold text-white">{value} <span className="text-sm font-normal text-slate-500">{suffix}</span></span>
    )}
  </div>
);

export default Profile;
