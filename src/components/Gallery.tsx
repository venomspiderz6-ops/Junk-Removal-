import { useState, useEffect } from 'react';
import { X, Plus, Trash2, Star } from 'lucide-react';
import { supabase, GalleryItem } from '../lib/supabase';
import { useAuth } from '../contexts/AuthContext';
import ImageUpload from './ImageUpload';

export default function Gallery() {
  const [items, setItems] = useState<GalleryItem[]>([]);
  const [selectedImage, setSelectedImage] = useState<GalleryItem | null>(null);
  const [isAdding, setIsAdding] = useState(false);
  const [filter, setFilter] = useState<string>('all');
  const [newItem, setNewItem] = useState({
    image_url: '',
    title: '',
    description: '',
    category: 'junk_removal',
  });
  const { isAdmin } = useAuth();

  useEffect(() => {
    loadGalleryItems();

    const channel = supabase
      .channel('gallery-items-changes')
      .on('postgres_changes',
        { event: '*', schema: 'public', table: 'gallery_items' },
        () => {
          loadGalleryItems();
        }
      )
      .subscribe();

    return () => {
      supabase.removeChannel(channel);
    };
  }, []);

  const loadGalleryItems = async () => {
    const { data, error } = await supabase
      .from('gallery_items')
      .select('*')
      .order('display_order');

    if (!error && data) {
      setItems(data);
    }
  };

  const handleAddItem = async () => {
    if (!newItem.image_url.trim() || !newItem.title.trim()) return;

    const { error } = await supabase.from('gallery_items').insert({
      ...newItem,
      display_order: items.length,
    });

    if (!error) {
      setNewItem({
        image_url: '',
        title: '',
        description: '',
        category: 'junk_removal',
      });
      setIsAdding(false);
      loadGalleryItems();
    }
  };

  const handleDeleteItem = async (id: string) => {
    const { error } = await supabase.from('gallery_items').delete().eq('id', id);

    if (!error) {
      loadGalleryItems();
    }
  };

  const handleToggleFeatured = async (item: GalleryItem) => {
    const { error } = await supabase
      .from('gallery_items')
      .update({ is_featured: !item.is_featured })
      .eq('id', item.id);

    if (!error) {
      loadGalleryItems();
    }
  };

  const categories = [
    { value: 'all', label: 'All Projects' },
    { value: 'junk_removal', label: 'Junk Removal' },
    { value: 'garage_storage', label: 'Garage Storage' },
    { value: 'before_after', label: 'Before & After' },
  ];

  const filteredItems = filter === 'all'
    ? items
    : items.filter(item => item.category === filter);

  return (
    <section id="gallery" className="py-20 bg-gray-50">
      <div className="container mx-auto px-4">
        <div className="text-center mb-12">
          <h2 className="text-4xl md:text-5xl font-bold text-gray-800 mb-4">
            Our Work Gallery
          </h2>
          <p className="text-xl text-gray-600 max-w-2xl mx-auto">
            See the transformations we've accomplished for our satisfied customers
          </p>
        </div>

        <div className="flex flex-wrap justify-center gap-4 mb-8">
          {categories.map((cat) => (
            <button
              key={cat.value}
              onClick={() => setFilter(cat.value)}
              className={`px-6 py-2 rounded-full font-medium transition-all ${
                filter === cat.value
                  ? 'bg-blue-600 text-white shadow-lg'
                  : 'bg-white text-gray-700 hover:bg-gray-100'
              }`}
            >
              {cat.label}
            </button>
          ))}
        </div>

        {isAdmin && (
          <div className="mb-8 text-center">
            {!isAdding ? (
              <button
                onClick={() => setIsAdding(true)}
                className="inline-flex items-center space-x-2 bg-blue-600 text-white px-6 py-3 rounded-lg hover:bg-blue-700 transition-colors shadow-lg"
              >
                <Plus size={20} />
                <span>Add Gallery Item</span>
              </button>
            ) : (
              <div className="bg-white p-6 rounded-lg shadow-lg max-w-2xl mx-auto">
                <h3 className="text-xl font-bold mb-4">Add New Gallery Item</h3>
                <div className="space-y-4">
                  <ImageUpload
                    bucket="gallery"
                    onImageUpload={(url) => setNewItem({ ...newItem, image_url: url })}
                    currentImage={newItem.image_url}
                    onRemove={() => setNewItem({ ...newItem, image_url: '' })}
                  />
                  <input
                    type="text"
                    value={newItem.title}
                    onChange={(e) => setNewItem({ ...newItem, title: e.target.value })}
                    placeholder="Title"
                    className="w-full px-4 py-2 border rounded-lg"
                  />
                  <textarea
                    value={newItem.description}
                    onChange={(e) => setNewItem({ ...newItem, description: e.target.value })}
                    placeholder="Description"
                    rows={3}
                    className="w-full px-4 py-2 border rounded-lg"
                  />
                  <select
                    value={newItem.category}
                    onChange={(e) => setNewItem({ ...newItem, category: e.target.value })}
                    className="w-full px-4 py-2 border rounded-lg"
                  >
                    <option value="junk_removal">Junk Removal</option>
                    <option value="garage_storage">Garage Storage</option>
                    <option value="before_after">Before & After</option>
                  </select>
                  <div className="flex gap-2">
                    <button
                      onClick={handleAddItem}
                      className="flex-1 bg-blue-600 text-white px-4 py-2 rounded-lg hover:bg-blue-700 transition-colors"
                    >
                      Add Item
                    </button>
                    <button
                      onClick={() => setIsAdding(false)}
                      className="flex-1 bg-gray-600 text-white px-4 py-2 rounded-lg hover:bg-gray-700 transition-colors"
                    >
                      Cancel
                    </button>
                  </div>
                </div>
              </div>
            )}
          </div>
        )}

        <div className="grid grid-cols-1 md:grid-cols-2 lg:grid-cols-3 gap-6">
          {filteredItems.map((item) => (
            <div
              key={item.id}
              className="group relative bg-white rounded-lg overflow-hidden shadow-lg hover:shadow-xl transition-all cursor-pointer"
            >
              <div
                className="aspect-[4/3] bg-cover bg-center"
                style={{ backgroundImage: `url(${item.image_url})` }}
                onClick={() => setSelectedImage(item)}
              >
                <div className="absolute inset-0 bg-black/0 group-hover:bg-black/50 transition-all flex items-center justify-center">
                  <div className="opacity-0 group-hover:opacity-100 transition-opacity text-white text-center p-4">
                    <h3 className="text-xl font-bold mb-2">{item.title}</h3>
                    <p className="text-sm">{item.description}</p>
                  </div>
                </div>
              </div>

              {isAdmin && (
                <div className="absolute top-2 right-2 flex gap-2">
                  <button
                    onClick={() => handleToggleFeatured(item)}
                    className={`p-2 rounded-full backdrop-blur-sm ${
                      item.is_featured
                        ? 'bg-yellow-500 text-white'
                        : 'bg-white/80 text-gray-700'
                    } hover:scale-110 transition-all`}
                    title={item.is_featured ? 'Remove from slideshow' : 'Add to slideshow'}
                  >
                    <Star size={18} fill={item.is_featured ? 'currentColor' : 'none'} />
                  </button>
                  <button
                    onClick={() => handleDeleteItem(item.id)}
                    className="p-2 bg-red-500 text-white rounded-full hover:bg-red-600 transition-colors backdrop-blur-sm"
                  >
                    <Trash2 size={18} />
                  </button>
                </div>
              )}

              <div className="p-4">
                <h3 className="font-semibold text-lg text-gray-800">{item.title}</h3>
                <p className="text-sm text-gray-600 capitalize">{item.category.replace('_', ' ')}</p>
              </div>
            </div>
          ))}
        </div>

        {filteredItems.length === 0 && (
          <div className="text-center py-12">
            <p className="text-gray-600 text-lg">
              No gallery items yet. {isAdmin && 'Click "Add Gallery Item" to get started!'}
            </p>
          </div>
        )}

        {selectedImage && (
          <div
            className="fixed inset-0 z-50 bg-black/90 flex items-center justify-center p-4"
            onClick={() => setSelectedImage(null)}
          >
            <button
              className="absolute top-4 right-4 text-white hover:text-gray-300"
              onClick={() => setSelectedImage(null)}
            >
              <X size={32} />
            </button>
            <div className="max-w-5xl max-h-[90vh] overflow-auto">
              <img
                src={selectedImage.image_url}
                alt={selectedImage.title}
                className="w-full h-auto rounded-lg"
              />
              <div className="bg-white p-6 rounded-b-lg">
                <h3 className="text-2xl font-bold mb-2">{selectedImage.title}</h3>
                <p className="text-gray-600">{selectedImage.description}</p>
              </div>
            </div>
          </div>
        )}
      </div>
    </section>
  );
}
