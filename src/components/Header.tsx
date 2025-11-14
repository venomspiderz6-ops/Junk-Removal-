import { useState } from 'react';
import { Menu, X, Phone, Mail, LogIn, LogOut, Building2 } from 'lucide-react';
import { useAuth } from '../contexts/AuthContext';

interface HeaderProps {
  onLoginClick: () => void;
}

export default function Header({ onLoginClick }: HeaderProps) {
  const [isMenuOpen, setIsMenuOpen] = useState(false);
  const { isAdmin, signOut } = useAuth();

  const handleSignOut = async () => {
    try {
      await signOut();
    } catch (error) {
      console.error('Error signing out:', error);
    }
  };

  const navLinks = [
    { href: '#home', label: 'Home' },
    { href: '#about', label: 'About' },
    { href: '#gallery', label: 'Gallery' },
    { href: '#services', label: 'Services' },
    { href: '#blog', label: 'Blog' },
    { href: '#contact', label: 'Contact' },
  ];

  return (
    <header className="fixed top-0 left-0 right-0 z-50 bg-white/95 backdrop-blur-sm shadow-md">
      <div className="container mx-auto px-4">
        <div className="flex items-center justify-between py-3">
          <div className="flex items-center space-x-3">
            <img
              src="/Round logo black.png"
              alt="High Priority Solutions Logo"
              className="w-12 h-12 object-contain"
            />
            <div className="text-2xl font-bold text-gray-900">
              High Priority Solutions
            </div>
          </div>

          <nav className="hidden lg:flex items-center space-x-1">
            {navLinks.map((link) => (
              <a
                key={link.href}
                href={link.href}
                className="px-4 py-2.5 text-sm font-semibold text-gray-700 hover:text-blue-600 hover:bg-blue-50 rounded-md transition-all duration-200 border border-transparent hover:border-blue-200"
              >
                {link.label}
              </a>
            ))}
            {isAdmin ? (
              <button
                onClick={handleSignOut}
                className="flex items-center space-x-1.5 px-4 py-2.5 text-sm font-semibold text-white bg-red-600 hover:bg-red-700 rounded-md transition-all duration-200 ml-2"
              >
                <LogOut size={16} />
                <span>Logout</span>
              </button>
            ) : (
              <button
                onClick={onLoginClick}
                className="flex items-center space-x-1.5 px-4 py-2.5 text-sm font-semibold text-gray-700 hover:text-blue-600 hover:bg-blue-50 rounded-md transition-all duration-200 border border-gray-300 hover:border-blue-400 ml-2"
              >
                <LogIn size={16} />
                <span>Admin</span>
              </button>
            )}
          </nav>

          <div className="hidden md:flex lg:hidden items-center space-x-6">
            <div className="flex items-center space-x-4 text-sm text-gray-600">
              <a href="tel:317-732-8692" className="flex items-center hover:text-blue-600 transition-colors">
                <Phone size={16} className="mr-1" />
                317-732-8692
              </a>
              <a href="mailto:highprioritysolutions@gmail.com" className="flex items-center hover:text-blue-600 transition-colors">
                <Mail size={16} className="mr-1" />
                Contact Us
              </a>
            </div>
          </div>

          <div className="hidden lg:flex items-center space-x-4 text-sm font-medium">
            <a href="tel:317-732-8692" className="flex items-center text-gray-600 hover:text-blue-600 transition-colors">
              <Phone size={16} className="mr-1.5" />
              317-732-8692
            </a>
            <a href="mailto:highprioritysolutions@gmail.com" className="flex items-center text-gray-600 hover:text-blue-600 transition-colors">
              <Mail size={16} className="mr-1.5" />
              Contact Us
            </a>
          </div>

          <button
            onClick={() => setIsMenuOpen(!isMenuOpen)}
            className="lg:hidden text-gray-600 hover:text-blue-600"
            aria-label="Toggle menu"
          >
            {isMenuOpen ? <X size={24} /> : <Menu size={24} />}
          </button>
        </div>

        <nav className={`${isMenuOpen ? 'block' : 'hidden'} lg:hidden pb-3`}>
          <ul className="flex flex-col space-y-2">
            {navLinks.map((link) => (
              <li key={link.href}>
                <a
                  href={link.href}
                  className="block px-4 py-2.5 text-sm font-semibold text-gray-700 hover:text-blue-600 hover:bg-blue-50 rounded-md transition-all duration-200 border border-gray-200 hover:border-blue-300"
                  onClick={() => setIsMenuOpen(false)}
                >
                  {link.label}
                </a>
              </li>
            ))}
            <li>
              {isAdmin ? (
                <button
                  onClick={handleSignOut}
                  className="w-full flex items-center justify-center space-x-1.5 px-4 py-2.5 text-sm font-semibold text-white bg-red-600 hover:bg-red-700 rounded-md transition-all duration-200"
                >
                  <LogOut size={16} />
                  <span>Admin Logout</span>
                </button>
              ) : (
                <button
                  onClick={onLoginClick}
                  className="w-full flex items-center justify-center space-x-1.5 px-4 py-2.5 text-sm font-semibold text-gray-700 hover:text-blue-600 hover:bg-blue-50 rounded-md transition-all duration-200 border border-gray-300 hover:border-blue-400"
                >
                  <LogIn size={16} />
                  <span>Admin</span>
                </button>
              )}
            </li>
            <li className="pt-2 border-t border-gray-200">
              <a href="tel:317-732-8692" className="flex items-center px-4 py-2 text-sm text-gray-600 hover:text-blue-600 transition-colors">
                <Phone size={16} className="mr-2" />
                317-732-8692
              </a>
              <a href="mailto:highprioritysolutions@gmail.com" className="flex items-center px-4 py-2 text-sm text-gray-600 hover:text-blue-600 transition-colors">
                <Mail size={16} className="mr-2" />
                Contact Us
              </a>
            </li>
          </ul>
        </nav>
      </div>
    </header>
  );
}
