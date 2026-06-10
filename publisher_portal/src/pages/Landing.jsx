import React from 'react';
import { Link, Navigate } from 'react-router-dom';
import { useAuth } from '../context/AuthContext';
import { PenTool, Globe, TrendingUp } from 'lucide-react';

export default function Landing() {
  const { user } = useAuth();

  if (user) {
    return <Navigate to="/dashboard" replace />;
  }

  return (
    <div className="container" style={{ textAlign: 'center', padding: '4rem 1rem' }}>
      <h1 style={{ fontSize: '3rem', marginBottom: '1.5rem', color: 'var(--primary-color)' }}>
        Publish to DemoProject
      </h1>
      <p style={{ fontSize: '1.25rem', color: 'var(--text-muted)', maxWidth: '600px', margin: '0 auto 3rem' }}>
        Join our network of elite journalists and content creators. Write, manage, and publish your news articles directly to the DemoProject mobile application.
      </p>

      <div style={{ display: 'flex', justifyContent: 'center', gap: '1rem', marginBottom: '4rem' }}>
        <Link to="/register" className="btn btn-primary" style={{ fontSize: '1.1rem', padding: '1rem 2rem' }}>
          Start Publishing Today
        </Link>
        <Link to="/login" className="btn btn-secondary" style={{ fontSize: '1.1rem', padding: '1rem 2rem' }}>
          Login to Dashboard
        </Link>
      </div>

      <div style={{ display: 'grid', gridTemplateColumns: 'repeat(auto-fit, minmax(300px, 1fr))', gap: '2rem', textAlign: 'left' }}>
        <div className="card">
          <PenTool size={32} color="var(--primary-color)" style={{ marginBottom: '1rem' }} />
          <h3>Powerful Editor</h3>
          <p style={{ color: 'var(--text-muted)', marginTop: '0.5rem' }}>Write and format your articles with ease. Upload cover images and organize by category.</p>
        </div>
        <div className="card">
          <Globe size={32} color="var(--primary-color)" style={{ marginBottom: '1rem' }} />
          <h3>Global Reach</h3>
          <p style={{ color: 'var(--text-muted)', marginTop: '0.5rem' }}>Instantly publish your articles directly to thousands of users on the DemoProject app.</p>
        </div>
        <div className="card">
          <TrendingUp size={32} color="var(--primary-color)" style={{ marginBottom: '1rem' }} />
          <h3>Manage Content</h3>
          <p style={{ color: 'var(--text-muted)', marginTop: '0.5rem' }}>Full CRUD control over your articles. Edit anytime or retract publications when necessary.</p>
        </div>
      </div>
    </div>
  );
}
