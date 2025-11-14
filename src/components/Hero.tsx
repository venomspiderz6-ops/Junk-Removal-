import { useState, useEffect } from 'react';
import { ChevronLeft, ChevronRight, X, Edit2 } from 'lucide-react';
import { supabase, GalleryItem } from '../lib/supabase';
import { useAuth } from '../contexts/AuthContext';
import ImageUpload from './ImageUpload';

export default function Hero() {
  const [slides, setSlides] = useState<GalleryItem[]>([]);
  const [currentSlide, setCurrentSlide] = useState(0);
  const [isEditing, setIsEditing] = useState(false);
  const [editingSlide, setEditingSlide] = useState<string | null>(null);
  const [newImage, setNewImage] = useState({ url: '', title: '' });
  const [editImage, setEditImage] = useState({ url: '', title: '' });
  const { isAdmin, user } = useAuth();


  useEffect(() => {
    loadFeaturedImages();

    const channel = supabase
      .channel('gallery-changes')
      .on('postgres_changes',
        { event: '*', schema: 'public', table: 'gallery_items' },
        () => {
          loadFeaturedImages();
        }
      )
      .subscribe();

    return () => {
      supabase.removeChannel(channel);
    };
  }, []);

  useEffect(() => {
    if (slides.length === 0) return;
    const timer = setInterval(() => {
      setCurrentSlide((prev) => (prev + 1) % slides.length);
    }, 5000);
    return () => clearInterval(timer);
  }, [slides.length]);

  const loadFeaturedImages = async () => {
    const { data, error } = await supabase
      .from('gallery_items')
      .select('*')
      .eq('is_featured', true)
      .order('display_order');

    if (!error && data) {
      setSlides(data);
    }
  };

  const defaultSlides = [
    {
      id: '1',
      image_url: 'https://images.pexels.com/photos/2724749/pexels-photo-2724749.jpeg?auto=compress&cs=tinysrgb&w=1920',
      title: 'Professional Junk Removal',
      description: 'Expert junk removal services for homes and businesses',
    },
    {
      id: '2',
      image_url: 'https://images.pexels.com/photos/1350789/pexels-photo-1350789.jpeg?auto=compress&cs=tinysrgb&w=1920',
      title: 'Garage Storage Solutions',
      description: 'Custom garage organization and storage installation',
    },
    {
      id: '3',
      image_url: 'https://images.pexels.com/photos/1358912/pexels-photo-1358912.jpeg?auto=compress&cs=tinysrgb&w=1920',
      title: 'Transform Your Space',
      description: 'From cluttered to organized - we make it happen',
    },
  ];

  const displaySlides = slides.length > 0 ? slides : defaultSlides;

  const nextSlide = () => {
    setCurrentSlide((prev) => (prev + 1) % displaySlides.length);
  };

  const prevSlide = () => {
    setCurrentSlide((prev) => (prev - 1 + displaySlides.length) % displaySlides.length);
  };

  const handleAddSlide = async () => {
    if (!newImage.url.trim()) return;

    const { error } = await supabase.from('gallery_items').insert({
      image_url: newImage.url,
      title: newImage.title || 'Hero Image',
      is_featured: true,
      display_order: displaySlides.length,
    });

    if (!error) {
      setNewImage({ url: '', title: '' });
      setIsEditing(false);
      loadFeaturedImages();
    }
  };

  const handleDeleteSlide = async (id: string) => {
    const { error } = await supabase
      .from('gallery_items')
      .delete()
      .eq('id', id);

    if (!error) {
      loadFeaturedImages();
      if (currentSlide >= displaySlides.length - 1) {
        setCurrentSlide(Math.max(0, displaySlides.length - 2));
      }
    }
  };

  const handleEditSlide = (slide: GalleryItem | any) => {
    setEditingSlide(slide.id);
    setEditImage({ url: slide.image_url, title: slide.title || '' });
  };

  const handleUpdateSlide = async () => {
    if (!editingSlide || !editImage.url.trim()) return;

    const { error } = await supabase
      .from('gallery_items')
      .update({
        image_url: editImage.url,
        title: editImage.title || 'Hero Image',
      })
      .eq('id', editingSlide);

    if (!error) {
      setEditingSlide(null);
      setEditImage({ url: '', title: '' });
      loadFeaturedImages();
    }
  };

  return (
    <div className="relative h-screen w-full overflow-hidden">
      {displaySlides.map((slide, index) => (
        <div
          key={slide.id}
          className={`absolute inset-0 transition-opacity duration-1000 ${
            index === currentSlide ? 'opacity-100' : 'opacity-0'
          }`}
        >
          <div
            className="absolute inset-0 bg-cover bg-center"
            style={{ backgroundImage: `url(${slide.image_url})` }}
          >
            <div className="absolute inset-0 bg-black/40" />
          </div>
          <div className="relative z-10 flex h-full items-center justify-center">
            <div className="text-center text-white px-4 max-w-4xl">
              <h1 className="text-5xl md:text-7xl font-bold mb-6 drop-shadow-lg">
                High Priority Solutions
              </h1>
              <p className="text-xl md:text-3xl mb-8 drop-shadow-md">
                {slide.title || 'Professional Junk Removal & Garage Storage Installation'}
              </p>
              <a
                href="#contact"
                className="inline-block bg-blue-600 hover:bg-blue-700 text-white font-semibold px-8 py-4 rounded-lg text-lg transition-colors shadow-lg"
              >
                Get Your Free Quote
              </a>
            </div>
          </div>
          {isAdmin && index === currentSlide && (
            <div className="absolute top-4 left-4 z-50 flex gap-2">
              {slides.length === 0 ? (
                <div className="bg-yellow-500/90 backdrop-blur-sm text-white px-3 py-2 rounded-lg text-sm font-semibold shadow-lg">
                  Default slides - Add your first slide using the button on the right →
                </div>
              ) : (
                <>
                  <button
                    onClick={() => handleEditSlide(slide)}
                    className="bg-blue-600 hover:bg-blue-700 text-white px-4 py-3 rounded-lg transition-colors shadow-2xl flex items-center gap-2 font-bold text-lg border-2 border-white"
                    aria-label="Edit slide"
                  >
                    <Edit2 size={20} />
                    <span>EDIT</span>
                  </button>
                  <button
                    onClick={() => {
                      if (confirm('Delete this slide?')) {
                        handleDeleteSlide(slide.id);
                      }
                    }}
                    className="bg-red-600 hover:bg-red-700 text-white px-4 py-3 rounded-lg transition-colors shadow-2xl flex items-center gap-2 font-bold text-lg border-2 border-white"
                    aria-label="Delete slide"
                  >
                    <X size={20} />
                    <span>DELETE</span>
                  </button>
                </>
              )}
            </div>
          )}
        </div>
      ))}

      {displaySlides.length > 1 && (
        <>
          <button
            onClick={prevSlide}
            className="absolute left-4 top-1/2 -translate-y-1/2 z-20 bg-white/20 hover:bg-white/30 backdrop-blur-sm text-white p-3 rounded-full transition-all"
            aria-label="Previous slide"
          >
            <ChevronLeft size={32} />
          </button>
          <button
            onClick={nextSlide}
            className="absolute right-4 top-1/2 -translate-y-1/2 z-20 bg-white/20 hover:bg-white/30 backdrop-blur-sm text-white p-3 rounded-full transition-all"
            aria-label="Next slide"
          >
            <ChevronRight size={32} />
          </button>

          <div className="absolute bottom-8 left-1/2 -translate-x-1/2 z-20 flex gap-2">
            {displaySlides.map((_, index) => (
              <button
                key={index}
                onClick={() => setCurrentSlide(index)}
                className={`w-3 h-3 rounded-full transition-all ${
                  index === currentSlide ? 'bg-white w-8' : 'bg-white/50'
                }`}
                aria-label={`Go to slide ${index + 1}`}
              />
            ))}
          </div>
        </>
      )}

      {isAdmin && (
        <div className="fixed top-4 right-4 z-50 flex flex-col gap-2">
          {!isEditing && !editingSlide && (
            <button
              onClick={() => setIsEditing(true)}
              className="bg-blue-600 hover:bg-blue-700 text-white px-4 py-3 rounded-lg transition-colors shadow-xl font-bold text-center"
            >
              + Add Slide
            </button>
          )}
          {isEditing && (
            <button
              onClick={() => setIsEditing(false)}
              className="bg-gray-600 hover:bg-gray-700 text-white px-4 py-2 rounded-lg transition-colors shadow-xl font-bold text-center text-sm"
            >
              Cancel
            </button>
          )}
          {editingSlide && (
            <button
              onClick={() => setEditingSlide(null)}
              className="bg-gray-600 hover:bg-gray-700 text-white px-4 py-2 rounded-lg transition-colors shadow-xl font-bold text-center text-sm"
            >
              Cancel Edit
            </button>
          )}
        </div>
      )}

      {isAdmin && isEditing && (
        <div className="fixed inset-0 z-50 flex items-center justify-center bg-black/50 backdrop-blur-sm">
          <div className="bg-white rounded-xl shadow-2xl w-full max-w-md mx-4 p-6">
            <h3 className="text-2xl font-bold text-gray-800 mb-4">Add New Slide</h3>
            <div className="space-y-4">
              <ImageUpload
                bucket="gallery"
                onImageUpload={(url) => setNewImage({ ...newImage, url })}
                currentImage={newImage.url}
                onRemove={() => setNewImage({ ...newImage, url: '' })}
              />
              <input
                type="text"
                value={newImage.title}
                onChange={(e) => setNewImage({ ...newImage, title: e.target.value })}
                placeholder="Slide Title (optional)"
                className="w-full px-4 py-3 border border-gray-300 rounded-lg focus:ring-2 focus:ring-blue-500 focus:border-transparent text-gray-800"
              />
              <div className="flex gap-3 pt-2">
                <button
                  onClick={handleAddSlide}
                  disabled={!newImage.url.trim()}
                  className="flex-1 bg-blue-600 hover:bg-blue-700 disabled:bg-gray-300 disabled:cursor-not-allowed text-white px-6 py-3 rounded-lg transition-colors font-semibold"
                >
                  Add Slide
                </button>
                <button
                  onClick={() => {
                    setIsEditing(false);
                    setNewImage({ url: '', title: '' });
                  }}
                  className="px-6 py-3 bg-gray-500 hover:bg-gray-600 text-white rounded-lg transition-colors font-semibold"
                >
                  Cancel
                </button>
              </div>
            </div>
          </div>
        </div>
      )}

      {isAdmin && editingSlide && (
        <div className="fixed inset-0 z-50 flex items-center justify-center bg-black/50 backdrop-blur-sm">
          <div className="bg-white rounded-xl shadow-2xl w-full max-w-md mx-4 p-6">
            <h3 className="text-2xl font-bold text-gray-800 mb-4">Edit Slide</h3>
            <div className="space-y-4">
              <ImageUpload
                bucket="gallery"
                onImageUpload={(url) => setEditImage({ ...editImage, url })}
                currentImage={editImage.url}
                onRemove={() => setEditImage({ ...editImage, url: '' })}
              />
              <input
                type="text"
                value={editImage.title}
                onChange={(e) => setEditImage({ ...editImage, title: e.target.value })}
                placeholder="Slide Title (optional)"
                className="w-full px-4 py-3 border border-gray-300 rounded-lg focus:ring-2 focus:ring-blue-500 focus:border-transparent text-gray-800"
              />
              <div className="flex gap-3 pt-2">
                <button
                  onClick={handleUpdateSlide}
                  disabled={!editImage.url.trim()}
                  className="flex-1 bg-blue-600 hover:bg-blue-700 disabled:bg-gray-300 disabled:cursor-not-allowed text-white px-6 py-3 rounded-lg transition-colors font-semibold"
                >
                  Update Slide
                </button>
                <button
                  onClick={() => {
                    setEditingSlide(null);
                    setEditImage({ url: '', title: '' });
                  }}
                  className="px-6 py-3 bg-gray-500 hover:bg-gray-600 text-white rounded-lg transition-colors font-semibold"
                >
                  Cancel
                </button>
              </div>
            </div>
          </div>
        </div>
      )}
    </div>
  );
}
