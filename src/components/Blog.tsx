import { useState, useEffect } from 'react';
import { Calendar, User, Plus, Edit2, Trash2, X } from 'lucide-react';
import { supabase, BlogPost } from '../lib/supabase';
import { useAuth } from '../contexts/AuthContext';
import ImageUpload from './ImageUpload';

export default function Blog() {
  const [posts, setPosts] = useState<BlogPost[]>([]);
  const [selectedPost, setSelectedPost] = useState<BlogPost | null>(null);
  const [isEditing, setIsEditing] = useState(false);
  const [editPost, setEditPost] = useState<Partial<BlogPost>>({
    title: '',
    slug: '',
    content: '',
    excerpt: '',
    featured_image_url: '',
    published: false,
  });
  const { isAdmin } = useAuth();

  useEffect(() => {
    loadPosts();
  }, [isAdmin]);

  const loadPosts = async () => {
    let query = supabase.from('blog_posts').select('*').order('created_at', { ascending: false });

    if (!isAdmin) {
      query = query.eq('published', true);
    }

    const { data, error } = await query;
    if (!error && data) {
      setPosts(data);
    }
  };

  const handleSave = async () => {
    if (!editPost.title || !editPost.content) return;

    const slug = editPost.slug || editPost.title.toLowerCase().replace(/[^a-z0-9]+/g, '-');

    if (editPost.id) {
      const { error } = await supabase
        .from('blog_posts')
        .update({
          ...editPost,
          slug,
          updated_at: new Date().toISOString(),
        })
        .eq('id', editPost.id);

      if (!error) {
        setIsEditing(false);
        setEditPost({
          title: '',
          slug: '',
          content: '',
          excerpt: '',
          featured_image_url: '',
          published: false,
        });
        loadPosts();
      }
    } else {
      const { error } = await supabase.from('blog_posts').insert({
        ...editPost,
        slug,
      });

      if (!error) {
        setIsEditing(false);
        setEditPost({
          title: '',
          slug: '',
          content: '',
          excerpt: '',
          featured_image_url: '',
          published: false,
        });
        loadPosts();
      }
    }
  };

  const handleEdit = (post: BlogPost) => {
    setEditPost(post);
    setIsEditing(true);
  };

  const handleDelete = async (id: string) => {
    if (!confirm('Are you sure you want to delete this post?')) return;

    const { error } = await supabase.from('blog_posts').delete().eq('id', id);

    if (!error) {
      loadPosts();
    }
  };

  const formatDate = (dateString: string) => {
    return new Date(dateString).toLocaleDateString('en-US', {
      year: 'numeric',
      month: 'long',
      day: 'numeric',
    });
  };

  return (
    <section id="blog" className="py-20 bg-white">
      <div className="container mx-auto px-4">
        <div className="text-center mb-12">
          <h2 className="text-4xl md:text-5xl font-bold text-gray-800 mb-4">Our Blog</h2>
          <p className="text-xl text-gray-600 max-w-2xl mx-auto">
            Tips, tricks, and insights about organization, junk removal, and home improvement
          </p>
        </div>

        {isAdmin && (
          <div className="mb-8 text-center">
            {!isEditing ? (
              <button
                onClick={() => setIsEditing(true)}
                className="inline-flex items-center space-x-2 bg-blue-600 text-white px-6 py-3 rounded-lg hover:bg-blue-700 transition-colors shadow-lg"
              >
                <Plus size={20} />
                <span>New Blog Post</span>
              </button>
            ) : (
              <div className="bg-gray-50 p-6 rounded-lg max-w-4xl mx-auto text-left">
                <h3 className="text-2xl font-bold mb-4">
                  {editPost.id ? 'Edit Blog Post' : 'Create New Blog Post'}
                </h3>
                <div className="space-y-4">
                  <div>
                    <label className="block text-sm font-medium text-gray-700 mb-2">Title</label>
                    <input
                      type="text"
                      value={editPost.title}
                      onChange={(e) => setEditPost({ ...editPost, title: e.target.value })}
                      className="w-full px-4 py-2 border rounded-lg"
                    />
                  </div>
                  <div>
                    <label className="block text-sm font-medium text-gray-700 mb-2">Excerpt</label>
                    <textarea
                      value={editPost.excerpt}
                      onChange={(e) => setEditPost({ ...editPost, excerpt: e.target.value })}
                      rows={2}
                      className="w-full px-4 py-2 border rounded-lg"
                    />
                  </div>
                  <div>
                    <label className="block text-sm font-medium text-gray-700 mb-2">Content</label>
                    <textarea
                      value={editPost.content}
                      onChange={(e) => setEditPost({ ...editPost, content: e.target.value })}
                      rows={12}
                      className="w-full px-4 py-2 border rounded-lg"
                    />
                  </div>
                  <ImageUpload
                    bucket="blog_images"
                    currentImage={editPost.featured_image_url}
                    onImageUpload={(url) => setEditPost({ ...editPost, featured_image_url: url })}
                    onRemove={() => setEditPost({ ...editPost, featured_image_url: '' })}
                  />
                  <div className="flex items-center space-x-2">
                    <input
                      type="checkbox"
                      id="published"
                      checked={editPost.published}
                      onChange={(e) => setEditPost({ ...editPost, published: e.target.checked })}
                      className="w-4 h-4"
                    />
                    <label htmlFor="published" className="text-sm font-medium text-gray-700">
                      Published
                    </label>
                  </div>
                  <div className="flex gap-2">
                    <button
                      onClick={handleSave}
                      className="bg-green-600 text-white px-6 py-2 rounded-lg hover:bg-green-700 transition-colors"
                    >
                      Save
                    </button>
                    <button
                      onClick={() => {
                        setIsEditing(false);
                        setEditPost({
                          title: '',
                          slug: '',
                          content: '',
                          excerpt: '',
                          featured_image_url: '',
                          published: false,
                        });
                      }}
                      className="bg-gray-600 text-white px-6 py-2 rounded-lg hover:bg-gray-700 transition-colors"
                    >
                      Cancel
                    </button>
                  </div>
                </div>
              </div>
            )}
          </div>
        )}

        <div className="grid md:grid-cols-2 lg:grid-cols-3 gap-8 max-w-6xl mx-auto">
          {posts.map((post) => (
            <article
              key={post.id}
              className="bg-white rounded-lg overflow-hidden shadow-lg hover:shadow-xl transition-shadow cursor-pointer"
              onClick={() => setSelectedPost(post)}
            >
              {post.featured_image_url && (
                <div
                  className="h-48 bg-cover bg-center"
                  style={{ backgroundImage: `url(${post.featured_image_url})` }}
                />
              )}
              <div className="p-6">
                {!post.published && isAdmin && (
                  <span className="inline-block bg-yellow-100 text-yellow-800 text-xs px-2 py-1 rounded mb-2">
                    Draft
                  </span>
                )}
                <h3 className="text-xl font-bold text-gray-800 mb-2">{post.title}</h3>
                <p className="text-gray-600 mb-4 line-clamp-3">{post.excerpt}</p>
                <div className="flex items-center text-sm text-gray-500 space-x-4">
                  <div className="flex items-center">
                    <Calendar size={16} className="mr-1" />
                    {formatDate(post.created_at)}
                  </div>
                  <div className="flex items-center">
                    <User size={16} className="mr-1" />
                    {post.author}
                  </div>
                </div>
                {isAdmin && (
                  <div className="flex gap-2 mt-4">
                    <button
                      onClick={(e) => {
                        e.stopPropagation();
                        handleEdit(post);
                      }}
                      className="flex items-center space-x-1 bg-blue-600 text-white px-3 py-1 rounded hover:bg-blue-700 transition-colors text-sm"
                    >
                      <Edit2 size={14} />
                      <span>Edit</span>
                    </button>
                    <button
                      onClick={(e) => {
                        e.stopPropagation();
                        handleDelete(post.id);
                      }}
                      className="flex items-center space-x-1 bg-red-600 text-white px-3 py-1 rounded hover:bg-red-700 transition-colors text-sm"
                    >
                      <Trash2 size={14} />
                      <span>Delete</span>
                    </button>
                  </div>
                )}
              </div>
            </article>
          ))}
        </div>

        {posts.length === 0 && (
          <div className="text-center py-12">
            <p className="text-gray-600 text-lg">
              No blog posts yet. {isAdmin && 'Click "New Blog Post" to create your first post!'}
            </p>
          </div>
        )}

        {selectedPost && (
          <div
            className="fixed inset-0 z-50 bg-black/80 flex items-center justify-center p-4 overflow-y-auto"
            onClick={() => setSelectedPost(null)}
          >
            <div
              className="bg-white rounded-lg max-w-4xl w-full max-h-[90vh] overflow-y-auto"
              onClick={(e) => e.stopPropagation()}
            >
              <button
                onClick={() => setSelectedPost(null)}
                className="sticky top-4 float-right mr-4 text-gray-600 hover:text-gray-800"
              >
                <X size={32} />
              </button>
              {selectedPost.featured_image_url && (
                <img
                  src={selectedPost.featured_image_url}
                  alt={selectedPost.title}
                  className="w-full h-64 object-cover"
                />
              )}
              <div className="p-8">
                <h2 className="text-4xl font-bold text-gray-800 mb-4">{selectedPost.title}</h2>
                <div className="flex items-center text-sm text-gray-500 space-x-4 mb-6">
                  <div className="flex items-center">
                    <Calendar size={16} className="mr-1" />
                    {formatDate(selectedPost.created_at)}
                  </div>
                  <div className="flex items-center">
                    <User size={16} className="mr-1" />
                    {selectedPost.author}
                  </div>
                </div>
                <div className="prose max-w-none text-gray-700 leading-relaxed whitespace-pre-wrap">
                  {selectedPost.content}
                </div>
              </div>
            </div>
          </div>
        )}
      </div>
    </section>
  );
}
