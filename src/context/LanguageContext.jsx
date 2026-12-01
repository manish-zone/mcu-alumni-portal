import React, { createContext, useContext, useState } from 'react';
import { translations } from '../data/translations';

export const PORTAL_CONTENT_KEY = 'mcu_portal_content_settings';

export const DEFAULT_PORTAL_CONTENT = {
  alumniCount: '5000+',
  directoryTitleEn: 'Global Alumni Directory',
  directoryTitleHi: 'वैश्विक पूर्व छात्र निर्देशिका',
  directorySubtitleEn: 'Search and connect with over 5000 media and tech professionals worldwide.',
  directorySubtitleHi: 'विश्वभर में कार्यरत 5000+ पूर्व छात्रों से सीधे जुड़ें और संपर्क सूत्र स्थापित करें।',
  heroNetworkTickerEn: '🟢 Live Network: 5000+ Verified Alumni across Global Media & Tech Enterprises',
  heroNetworkTickerHi: '🟢 लाइव नेटवर्क: 5000+ सत्यापित पूर्व छात्र विश्वभर के मीडिया एवं IT संस्थानों में',
  heroDescriptionEn: 'Makhanlal Chaturvedi National University of Journalism and Communication connecting 5,000+ tech enthusiasts, developers, innovators, and IT professionals driving the future of technology.',
  heroDescriptionHi: 'माखनलाल चतुर्वेदी राष्ट्रीय पत्रकारिता एवं संचार विश्वविद्यालय देश-विदेश में कार्यरत 5,000+ टेक उत्साही, डेवलपर्स, इनोवेटर्स एवं IT विशेषज्ञों को जोड़ता है जो तकनीक के भविष्य को दिशा दे रहे हैं।',
  footerDescEn: "Asia's first national university dedicated to journalism and mass communication (estd. 1990). Connecting 5000+ alumni across leading national and international media houses, broadcasting networks, and creative institutions.",
  footerDescHi: 'एशिया का प्रथम पत्रकारिता एवं संचार विश्वविद्यालय (स्थापना 1990)। 5000 से अधिक पूर्व छात्र देश एवं दुनिया के प्रमुख मीडिया, प्रसारण, जनसंपर्क एवं तकनीकी संस्थानों में सेवारत हैं।',
};

const LanguageContext = createContext(null);

export const LanguageProvider = ({ children }) => {
  const [lang, setLang] = useState('en');

  const [portalContent, setPortalContent] = useState(() => {
    try {
      const stored = localStorage.getItem(PORTAL_CONTENT_KEY);
      if (stored) {
        const cleaned = stored
          .replace(/38,000\+/g, '5000+')
          .replace(/38,000/g, '5000');
        const parsed = JSON.parse(cleaned);
        if (
          typeof parsed.heroDescriptionEn === 'string' &&
          parsed.heroDescriptionEn.includes('shaping public discourse across the globe')
        ) {
          parsed.heroDescriptionEn = DEFAULT_PORTAL_CONTENT.heroDescriptionEn;
          parsed.heroDescriptionHi = DEFAULT_PORTAL_CONTENT.heroDescriptionHi;
        }
        return { ...DEFAULT_PORTAL_CONTENT, ...parsed };
      }
    } catch {}
    return DEFAULT_PORTAL_CONTENT;
  });

  const toggleLanguage = () => {
    setLang((prev) => (prev === 'en' ? 'hi' : 'en'));
  };

  const updatePortalContent = (newValues) => {
    setPortalContent((prev) => {
      const merged = { ...prev, ...newValues };
      try {
        localStorage.setItem(PORTAL_CONTENT_KEY, JSON.stringify(merged));
      } catch {}
      return merged;
    });
  };

  const resetPortalContent = () => {
    try {
      localStorage.removeItem(PORTAL_CONTENT_KEY);
    } catch {}
    setPortalContent(DEFAULT_PORTAL_CONTENT);
  };

  const baseT = translations[lang] || translations.en;
  const isHi = lang === 'hi';

  const t = {
    ...baseT,
    hero: {
      ...baseT.hero,
      description:
        (isHi ? portalContent.heroDescriptionHi : portalContent.heroDescriptionEn) ||
        baseT.hero?.description,
    },
    sections: {
      ...baseT.sections,
      directoryTitle:
        (isHi ? portalContent.directoryTitleHi : portalContent.directoryTitleEn) ||
        baseT.sections?.directoryTitle,
      directorySubtitle:
        (isHi ? portalContent.directorySubtitleHi : portalContent.directorySubtitleEn) ||
        baseT.sections?.directorySubtitle,
    },
    footer: {
      ...baseT.footer,
      description:
        (isHi ? portalContent.footerDescHi : portalContent.footerDescEn) ||
        baseT.footer?.description,
    },
  };

  return (
    <LanguageContext.Provider
      value={{
        lang,
        setLang,
        toggleLanguage,
        t,
        portalContent,
        updatePortalContent,
        resetPortalContent,
      }}
    >
      {children}
    </LanguageContext.Provider>
  );
};

export const useLanguage = () => {
  const context = useContext(LanguageContext);
  if (!context) {
    throw new Error("useLanguage must be used within a LanguageProvider");
  }
  return context;
};
