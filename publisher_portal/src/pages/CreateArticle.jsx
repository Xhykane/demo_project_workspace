import React, { useState } from 'react';
import { useNavigate } from 'react-router-dom';
import { supabase } from '../lib/supabase';
import { useAuth } from '../context/AuthContext';
import ArticleForm from '../components/ArticleForm';

export default function CreateArticle() {
  const [isSubmitting, setIsSubmitting] = useState(false);
  const { user } = useAuth();
  const navigate = useNavigate();

  const handleSubmit = async (articleData) => {
    setIsSubmitting(true);
    try {
      const { error } = await supabase
        .from('articles')
        .insert([
          {
            ...articleData,
            publisher_id: user.id
          }
        ]);

      if (error) throw error;
      navigate('/dashboard');
    } catch (error) {
      console.error('Error creating article:', error);
      alert('Error creating article: ' + error.message);
    } finally {
      setIsSubmitting(false);
    }
  };

  return (
    <div className="container">
      <h1 style={{ marginBottom: '2rem', color: 'var(--primary-color)' }}>Create New Article</h1>
      <ArticleForm onSubmit={handleSubmit} isSubmitting={isSubmitting} />
    </div>
  );
}
