import { Phone, Mail, MapPin } from 'lucide-react';

export default function Footer() {
  return (
    <footer className="bg-gray-900 text-white py-12">
      <div className="container mx-auto px-4">
        <div className="grid md:grid-cols-3 gap-8 mb-6">
          <div>
            <h3 className="text-2xl font-bold mb-4">High Priority Solutions LLC</h3>
            <p className="text-gray-400 leading-relaxed">
              Professional junk removal and garage storage installation services serving the
              Indianapolis area with dedication and expertise.
            </p>
          </div>

          <div>
            <h4 className="text-lg font-semibold mb-4">Contact Us</h4>
            <div className="space-y-3">
              <a
                href="tel:317-732-8692"
                className="flex items-center text-gray-400 hover:text-white transition-colors"
              >
                <Phone size={18} className="mr-2" />
                317-732-8692
              </a>
              <a
                href="mailto:highprioritysolutions@gmail.com"
                className="flex items-center text-gray-400 hover:text-white transition-colors"
              >
                <Mail size={18} className="mr-2" />
                highprioritysolutions@gmail.com
              </a>
              <div className="flex items-center text-gray-400">
                <MapPin size={18} className="mr-2" />
                Indianapolis & Surrounding Areas
              </div>
            </div>
          </div>

          <div>
            <h4 className="text-lg font-semibold mb-4">Quick Links</h4>
            <ul className="grid grid-cols-2 gap-x-4 gap-y-2">
              <li>
                <a href="#home" className="text-gray-400 hover:text-white transition-colors">
                  Home
                </a>
              </li>
              <li>
                <a href="#services" className="text-gray-400 hover:text-white transition-colors">
                  Services
                </a>
              </li>
              <li>
                <a href="#about" className="text-gray-400 hover:text-white transition-colors">
                  About
                </a>
              </li>
              <li>
                <a href="#blog" className="text-gray-400 hover:text-white transition-colors">
                  Blog
                </a>
              </li>
              <li>
                <a href="#gallery" className="text-gray-400 hover:text-white transition-colors">
                  Gallery
                </a>
              </li>
              <li>
                <a href="#contact" className="text-gray-400 hover:text-white transition-colors">
                  Contact
                </a>
              </li>
            </ul>
          </div>
        </div>

        <div className="pt-6 text-center text-gray-400">
          <p>&copy; {new Date().getFullYear()} High Priority Solutions LLC. All rights reserved.</p>
        </div>
      </div>
    </footer>
  );
}
