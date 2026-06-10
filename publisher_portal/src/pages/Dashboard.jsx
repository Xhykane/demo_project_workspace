import React, { useEffect, useState } from 'react';
import { Link } from 'react-router-dom';
import { supabase } from '../lib/supabase';
import { useAuth } from '../context/AuthContext';
import { Plus, Edit2, Trash2 } from 'lucide-react';

export default function Dashboard() {
  const [articles, setArticles] = useState([]);
  const [loading, setLoading] = useState(true);
  const { user } = useAuth();

  useEffect(() => {
    fetchArticles();
  }, [user]);

  const fetchArticles = async () => {
    try {
      const { data, error } = await supabase
        .from('articles')
        .select('*')
        .eq('publisher_id', user.id)
        .order('published_at', { ascending: false });

      if (error) throw error;
      setArticles(data || []);
    } catch (error) {
      console.error('Error fetching articles:', error);
      alert('Error fetching articles');
    } finally {
      setLoading(false);
    }
  };

  const handleDelete = async (id) => {
    if (!window.confirm('Are you sure you want to delete this article?')) return;

    try {
      const { error } = await supabase
        .from('articles')
        .delete()
        .eq('id', id);

      if (error) throw error;
      setArticles(articles.filter(a => a.id !== id));
    } catch (error) {
      console.error('Error deleting article:', error);
      alert('Error deleting article');
    }
  };

  if (loading) {
    return <div className="container" style={{ padding: '2rem 1rem' }}>Loading...</div>;
  }

  return (
    <div className="container">
      <div style={{ display: 'flex', justifyContent: 'space-between', alignItems: 'center', marginBottom: '2rem' }}>
        <h1 style={{ color: 'var(--primary-color)' }}>My Articles</h1>
        <Link to="/create-article" className="btn btn-primary">
          <Plus size={18} /> New Article
        </Link>
      </div>

      {articles.length === 0 ? (
        <div className="card" style={{ textAlign: 'center', padding: '4rem 2rem' }}>
          <p style={{ color: 'var(--text-muted)', fontSize: '1.25rem', marginBottom: '1.5rem' }}>You haven't published any articles yet.</p>
          <Link to="/create-article" className="btn btn-primary">Create Your First Article</Link>
        </div>
      ) : (
        <div style={{ display: 'grid', gap: '1.5rem' }}>
          {articles.map(article => (
            <div key={article.id} className="card" style={{ display: 'flex', gap: '1.5rem', alignItems: 'center' }}>
              <img 
                src={article.image_url} 
                alt={article.title} 
                style={{ width: '120px', height: '120px', objectFit: 'cover', borderRadius: 'var(--radius)' }}
                onError={(e) => { e.target.src = 'https://via.placeholder.com/120' }}
              />
              <div style={{ flex: 1 }}>
                <div style={{ display: 'flex', justifyContent: 'space-between', alignItems: 'flex-start' }}>
                  <h3 style={{ fontSize: '1.25rem', marginBottom: '0.5rem' }}>{article.title}</h3>
                  <div style={{ display: 'flex', gap: '0.5rem' }}>
                    <Link to={`/edit-article/${article.id}`} className="btn btn-secondary" style={{ padding: '0.5rem' }}>
                      <Edit2 size={16} />
                    </Link>
                    <button onClick={() => handleDelete(article.id)} className="btn btn-danger" style={{ padding: '0.5rem' }}>
                      <Trash2 size={16} />
                    </button>
                  </div>
                </div>
                <p style={{ color: 'var(--text-muted)', marginBottom: '0.5rem' }}>{article.description.substring(0, 150)}...</p>
                <div style={{ display: 'flex', gap: '1rem', fontSize: '0.875rem', color: 'var(--text-muted)' }}>
                  <span style={{ backgroundColor: '#e2e8f0', padding: '0.25rem 0.75rem', borderRadius: '1rem', color: 'var(--text-main)' }}>
                    {article.category}
                  </span>
                  <span>{new Date(article.published_at).toLocaleDateString()}</span>
                </div>
              </div>
            </div>
          ))}
        </div>
      )}
    </div>
  );
}
