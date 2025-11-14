import { useState, useEffect } from 'react';
import { Edit2, Save, X } from 'lucide-react';
import { supabase, CompanyInfo } from '../lib/supabase';
import { useAuth } from '../contexts/AuthContext';
import ImageUpload from './ImageUpload';

export default function About() {
  const [aboutInfo, setAboutInfo] = useState<CompanyInfo | null>(null);
  const [isEditing, setIsEditing] = useState(false);
  const [editContent, setEditContent] = useState({ title: '', content: '', image_url: '' });
  const { isAdmin } = useAuth();

  useEffect(() => {
    loadAboutInfo();
  }, []);

  const loadAboutInfo = async () => {
    const { data, error } = await supabase
      .from('company_info')
      .select('*')
      .eq('section', 'about')
      .maybeSingle();

    if (!error && data) {
      setAboutInfo(data);
      setEditContent({
        title: data.title,
        content: data.content,
        image_url: data.image_url,
      });
    }
  };

  const handleSave = async () => {
    if (!aboutInfo) {
      const { error } = await supabase.from('company_info').insert({
        section: 'about',
        ...editContent,
      });
      if (!error) {
        setIsEditing(false);
        loadAboutInfo();
      }
    } else {
      const { error } = await supabase
        .from('company_info')
        .update({
          ...editContent,
          updated_at: new Date().toISOString(),
        })
        .eq('id', aboutInfo.id);

      if (!error) {
        setIsEditing(false);
        loadAboutInfo();
      }
    }
  };

  const defaultContent = {
    title: 'About High Priority Solutions',
    content:
      "High Priority Solutions LLC is your trusted partner for professional junk removal and custom garage storage installation services in the Indianapolis area. We understand that a cluttered space can be overwhelming, which is why we're committed to helping you reclaim your space and restore order to your home or business.\n\nWith years of experience in the industry, our team specializes in efficient junk removal services that handle everything from single-item pickups to complete property cleanouts. Whether you're decluttering your home, clearing out an estate, or managing a renovation project, we make the process simple and stress-free.\n\nBeyond junk removal, we excel in creating organized, functional garage spaces through our custom storage installation services. We design and install storage solutions that maximize your garage's potential, transforming it from a cluttered catch-all into an organized, efficient workspace.\n\nOur commitment to customer satisfaction, professional service, and environmental responsibility sets us apart. We donate and recycle whenever possible, ensuring that your unwanted items are disposed of responsibly.",
    image_url: 'https://images.pexels.com/photos/5025639/pexels-photo-5025639.jpeg?auto=compress&cs=tinysrgb&w=800',
  };

  const displayContent = aboutInfo || defaultContent;

  return (
    <section id="about" className="py-20 bg-white">
      <div className="container mx-auto px-4">
        {isAdmin && !isEditing && (
          <div className="text-right mb-4">
            <button
              onClick={() => setIsEditing(true)}
              className="inline-flex items-center space-x-2 bg-blue-600 text-white px-4 py-2 rounded-lg hover:bg-blue-700 transition-colors"
            >
              <Edit2 size={18} />
              <span>Edit About</span>
            </button>
          </div>
        )}

        {isEditing ? (
          <div className="bg-gray-50 p-6 rounded-lg">
            <h3 className="text-2xl font-bold mb-4">Edit About Section</h3>
            <div className="space-y-4">
              <div>
                <label className="block text-sm font-medium text-gray-700 mb-2">Title</label>
                <input
                  type="text"
                  value={editContent.title}
                  onChange={(e) => setEditContent({ ...editContent, title: e.target.value })}
                  className="w-full px-4 py-2 border rounded-lg"
                />
              </div>
              <div>
                <label className="block text-sm font-medium text-gray-700 mb-2">Content</label>
                <textarea
                  value={editContent.content}
                  onChange={(e) => setEditContent({ ...editContent, content: e.target.value })}
                  rows={12}
                  className="w-full px-4 py-2 border rounded-lg"
                />
              </div>
              <div>
                <ImageUpload
                  bucket="company_images"
                  onImageUpload={(url) => setEditContent({ ...editContent, image_url: url })}
                  currentImage={editContent.image_url}
                  onRemove={() => setEditContent({ ...editContent, image_url: '' })}
                />
              </div>
              <div className="flex gap-2">
                <button
                  onClick={handleSave}
                  className="flex items-center space-x-2 bg-green-600 text-white px-6 py-2 rounded-lg hover:bg-green-700 transition-colors"
                >
                  <Save size={18} />
                  <span>Save</span>
                </button>
                <button
                  onClick={() => {
                    setIsEditing(false);
                    if (aboutInfo) {
                      setEditContent({
                        title: aboutInfo.title,
                        content: aboutInfo.content,
                        image_url: aboutInfo.image_url,
                      });
                    }
                  }}
                  className="flex items-center space-x-2 bg-gray-600 text-white px-6 py-2 rounded-lg hover:bg-gray-700 transition-colors"
                >
                  <X size={18} />
                  <span>Cancel</span>
                </button>
              </div>
            </div>
          </div>
        ) : (
          <div className="grid md:grid-cols-2 gap-12 items-center">
            <div>
              <h2 className="text-4xl md:text-5xl font-bold text-gray-800 mb-6">
                {displayContent.title}
              </h2>
              <div className="space-y-4 text-gray-700 text-lg leading-relaxed">
                {displayContent.content.split('\n\n').map((paragraph, index) => (
                  <p key={index}>{paragraph}</p>
                ))}
              </div>
            </div>
            <div>
              <img
                src={displayContent.image_url}
                alt="High Priority Solutions"
                className="rounded-lg shadow-xl w-full h-auto"
              />
            </div>
          </div>
        )}
      </div>
    </section>
  );
}
