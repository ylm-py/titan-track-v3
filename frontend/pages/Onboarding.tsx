import React, { useState } from 'react';
import { useNavigate } from 'react-router-dom';
import { useAppContext } from '../context/AppContext';
import { Dumbbell } from 'lucide-react';

interface OnboardingFormData {
  name: string;
  age: string;
  height: string;
  weight: string;
  goalWeight: string;
}

const Onboarding: React.FC = () => {
  const { updateProfile } = useAppContext();
  const navigate = useNavigate();
  
  const [formData, setFormData] = useState<OnboardingFormData>({
    name: '',
    age: '',
    height: '',
    weight: '',
    goalWeight: ''
  });

  const handleChange = (e: React.ChangeEvent<HTMLInputElement>) => {
    const { name, value } = e.target;
    setFormData(previous => ({ ...previous, [name]: value }));
  };

  const handleSubmit = async (e: React.SyntheticEvent<HTMLFormElement>) => {
    e.preventDefault();
    updateProfile({
      name: formData.name || 'Athlete',
      age: Number.parseInt(formData.age, 10) || 25,
      height: Number.parseInt(formData.height, 10) || 175,
      weight: Number.parseFloat(formData.weight) || 70,
      goalWeight: Number.parseFloat(formData.goalWeight) || 70,
    });
    await navigate('/');
  };

  return (
    <div className="min-h-screen flex items-center justify-center bg-dark-bg p-4">
      <div className="w-full max-w-md bg-dark-surface p-8 rounded-2xl shadow-xl border border-dark-border">
        <div className="flex flex-col items-center mb-8">
          <div className="w-16 h-16 bg-brand rounded-2xl flex items-center justify-center mb-4 shadow-lg shadow-brand/20">
            <Dumbbell size={32} className="text-white" />
          </div>
          <h1 className="text-2xl font-bold text-white">Welcome to TitanTrack</h1>
          <p className="text-slate-400 text-center mt-2">Let's set up your profile to track your progress accurately.</p>
        </div>

        <form onSubmit={handleSubmit} className="space-y-4">
          <div>
            <label htmlFor="profile-name" className="block text-sm font-medium text-slate-300 mb-1">Name</label>
            <input
              id="profile-name"
              type="text"
              name="name"
              value={formData.name}
              onChange={handleChange}
              className="w-full bg-dark-bg border border-dark-border rounded-lg px-4 py-2.5 text-white focus:outline-none focus:border-brand focus:ring-1 focus:ring-brand transition-colors"
              placeholder="John Doe"
              required
            />
          </div>
          
          <div className="grid grid-cols-2 gap-4">
            <div>
              <label htmlFor="profile-age" className="block text-sm font-medium text-slate-300 mb-1">Age</label>
              <input
                id="profile-age"
                type="number"
                name="age"
                value={formData.age}
                onChange={handleChange}
                className="w-full bg-dark-bg border border-dark-border rounded-lg px-4 py-2.5 text-white focus:outline-none focus:border-brand focus:ring-1 focus:ring-brand transition-colors"
                placeholder="25"
                required
              />
            </div>
            <div>
              <label htmlFor="profile-height" className="block text-sm font-medium text-slate-300 mb-1">Height (cm)</label>
              <input
                id="profile-height"
                type="number"
                name="height"
                value={formData.height}
                onChange={handleChange}
                className="w-full bg-dark-bg border border-dark-border rounded-lg px-4 py-2.5 text-white focus:outline-none focus:border-brand focus:ring-1 focus:ring-brand transition-colors"
                placeholder="175"
                required
              />
            </div>
          </div>

          <div className="grid grid-cols-2 gap-4">
            <div>
              <label htmlFor="profile-weight" className="block text-sm font-medium text-slate-300 mb-1">Current Weight (kg)</label>
              <input
                id="profile-weight"
                type="number"
                step="0.1"
                name="weight"
                value={formData.weight}
                onChange={handleChange}
                className="w-full bg-dark-bg border border-dark-border rounded-lg px-4 py-2.5 text-white focus:outline-none focus:border-brand focus:ring-1 focus:ring-brand transition-colors"
                placeholder="75.5"
                required
              />
            </div>
            <div>
              <label htmlFor="profile-goal-weight" className="block text-sm font-medium text-slate-300 mb-1">Goal Weight (kg)</label>
              <input
                id="profile-goal-weight"
                type="number"
                step="0.1"
                name="goalWeight"
                value={formData.goalWeight}
                onChange={handleChange}
                className="w-full bg-dark-bg border border-dark-border rounded-lg px-4 py-2.5 text-white focus:outline-none focus:border-brand focus:ring-1 focus:ring-brand transition-colors"
                placeholder="80.0"
              />
            </div>
          </div>

          <button
            type="submit"
            className="w-full bg-brand hover:bg-brand-dark text-white font-bold py-3 px-4 rounded-lg mt-6 transition-colors shadow-lg shadow-brand/20"
          >
            Start Tracking
          </button>
        </form>
      </div>
    </div>
  );
};

export default Onboarding;
