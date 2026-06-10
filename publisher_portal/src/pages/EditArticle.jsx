import React, { useState, useEffect } from 'react';
import { useNavigate, useParams } from 'react-router-dom';
import { supabase } from '../lib/supabase';
import ArticleForm from '../components/ArticleForm';

export default function EditArticle() {
  const [isSubmitting, setIsSubmitting] = useState(false);
  const [initialData, setInitialData] = useState(null);
  const [loading, setLoading] = useState(true);
  const { id } = useParams();
  const navigate = useNavigate();

  useEffect(() => {
    fetchArticle();
  }, [id]);

  const fetchArticle = async () => {
    try {
      const { data, error } = await supabase
        .from('articles')
        .select('*')
        .eq('id', id)
        .single();

      if (error) throw error;
      setInitialData(data);
    } catch (error) {
      console.error('Error fetching article:', error);
      alert('Error fetching article');
      navigate('/dashboard');
    } finally {
      setLoading(false);
    }
  };

  const handleSubmit = async (articleData) => {
    setIsSubmitting(true);
    try {
      const { error } = await supabase
        .from('articles')
        .update(articleData)
        .eq('id', id);

      if (error) throw error;
      navigate('/dashboard');
    } catch (error) {
      console.error('Error updating article:', error);
      alert('Error updating article: ' + error.message);
    } finally {
      setIsSubmitting(false);
    }
  };

  if (loading) return <div className="container" style={{ padding: '2rem 1rem' }}>Loading...</div>;
  if (!initialData) return <div className="container" style={{ padding: '2rem 1rem' }}>Article not found</div>;

  return (
    <div className="container">
      <h1 style={{ marginBottom: '2rem', color: 'var(--primary-color)' }}>Edit Article</h1>
      <ArticleForm initialData={initialData} onSubmit={handleSubmit} isSubmitting={isSubmitting} />
    </div>
  );
}
