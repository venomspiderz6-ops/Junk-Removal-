import { useState } from 'react';
import { AuthProvider } from './contexts/AuthContext';
import Header from './components/Header';
import Hero from './components/Hero';
import About from './components/About';
import Services from './components/Services';
import Gallery from './components/Gallery';
import Blog from './components/Blog';
import ContactForm from './components/ContactForm';
import Footer from './components/Footer';
import LoginModal from './components/LoginModal';

function App() {
  const [isLoginModalOpen, setIsLoginModalOpen] = useState(false);

  return (
    <AuthProvider>
      <div className="min-h-screen bg-white">
        <Header onLoginClick={() => setIsLoginModalOpen(true)} />

        <main>
          <div id="home">
            <Hero />
          </div>
          <About />
          <Services />
          <Gallery />
          <Blog />
          <ContactForm />
        </main>

        <Footer />

        <LoginModal isOpen={isLoginModalOpen} onClose={() => setIsLoginModalOpen(false)} />
      </div>
    </AuthProvider>
  );
}

export default App;
