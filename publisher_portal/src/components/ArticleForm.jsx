import React, { useState } from 'react';
import { useNavigate } from 'react-router-dom';

const CATEGORIES = [
  'general', 'technology', 'business', 'sports', 'entertainment', 'health', 'science'
];

export default function ArticleForm({ initialData = {}, onSubmit, isSubmitting }) {
  const [title, setTitle] = useState(initialData.title || '');
  const [description, setDescription] = useState(initialData.description || '');
  const [content, setContent] = useState(initialData.content || '');
  const [imageUrl, setImageUrl] = useState(initialData.image_url || '');
  const [category, setCategory] = useState(initialData.category || 'general');
  const [author, setAuthor] = useState(initialData.author || '');
  const [sourceName, setSourceName] = useState(initialData.source_name || '');
  const navigate = useNavigate();

  const handleSubmit = (e) => {
    e.preventDefault();
    onSubmit({
      title,
      description,
      content,
      image_url: imageUrl,
      category,
      author,
      source_name: sourceName
    });
  };

  return (
    <form onSubmit={handleSubmit} className="card">
      <div className="form-group">
        <label className="form-label">Title</label>
        <input type="text" value={title} onChange={e => setTitle(e.target.value)} required />
      </div>

      <div className="form-group">
        <label className="form-label">Description (Short summary)</label>
        <textarea 
          value={description} 
          onChange={e => setDescription(e.target.value)} 
          required 
          rows="3"
        />
      </div>

      <div className="form-group">
        <label className="form-label">Full Content</label>
        <textarea 
          value={content} 
          onChange={e => setContent(e.target.value)} 
          required 
          rows="10"
        />
      </div>

      <div className="form-group">
        <label className="form-label">Image URL</label>
        <input type="url" value={imageUrl} onChange={e => setImageUrl(e.target.value)} required />
      </div>

      <div style={{ display: 'grid', gridTemplateColumns: '1fr 1fr', gap: '1rem' }}>
        <div className="form-group">
          <label className="form-label">Category</label>
          <select value={category} onChange={e => setCategory(e.target.value)} required>
            {CATEGORIES.map(cat => (
              <option key={cat} value={cat}>{cat.charAt(0).toUpperCase() + cat.slice(1)}</option>
            ))}
          </select>
        </div>

        <div className="form-group">
          <label className="form-label">Author Name</label>
          <input type="text" value={author} onChange={e => setAuthor(e.target.value)} required />
        </div>
      </div>

      <div className="form-group">
        <label className="form-label">Source/Publisher Name</label>
        <input type="text" value={sourceName} onChange={e => setSourceName(e.target.value)} required />
      </div>

      <div style={{ display: 'flex', gap: '1rem', marginTop: '2rem' }}>
        <button type="submit" className="btn btn-primary" disabled={isSubmitting}>
          {isSubmitting ? 'Saving...' : 'Save Article'}
        </button>
        <button type="button" className="btn btn-secondary" onClick={() => navigate('/dashboard')}>
          Cancel
        </button>
      </div>
    </form>
  );
}
