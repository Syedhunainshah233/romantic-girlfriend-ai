# Romantic Girlfriend - AI Chats 💕

Roman Urdu + English AI companion chat app (Flutter + Google Gemini). **Sirf 20+ users ke liye.**

## Features
- 🎂 **Age gate**: date of birth check, 20 saal se kam umar wale aage nahi ja sakte
- 👩 **10 AI girls**: Inaya, Aiza, Aairah, Kashmala, Aynoor, Farha, Durrah, Chanda, Zara, Shehla. Har ek ki personality alag hai
- 💬 **Chat**: Roman Urdu aur English dono, chhote aur tez jawab, chat phone mein save rehti hai
- 🙈 **Soft refusal**: sexual baat par girl pyaar se mana karti hai ("Please aisi baatein na karo...")
- 🛡️ **3-layer safety**: apna keyword filter (English + Roman Urdu) → Gemini safety settings → AI ke jawab ka dobara check
- 🆘 **Self-harm support**: aisi baat par Umang helpline (0311-7786264) aur 1122/15 ka number deti hai
- 🚩 **Report button**: har AI message ke saath (Google Play AI policy ke liye zaroori)
- ℹ️ **AI disclaimer**: har jagah likha hai ke sab characters AI hain

## Project structure
```
lib/
  main.dart                  App start
  config.dart                API key, model, age limit
  data/characters.dart       10 girls ki details (naam, umar, personality)
  models/character.dart
  services/gemini_service.dart   AI se baat + system prompt (rules)
  services/safety_filter.dart    Sexual / self-harm words filter
  services/storage_service.dart  Chats, age check, reports save
  screens/age_gate_screen.dart
  screens/home_screen.dart       Girls ki list
  screens/chat_screen.dart
.github/workflows/build.yml  GitHub par APK khud banta hai
```

## 1) APK bina computer setup ke (GitHub se)
1. Gemini API key banayein: https://aistudio.google.com/app/apikey
2. Repo → **Settings → Secrets and variables → Actions → New repository secret**
   - Name: `GEMINI_API_KEY`, Value: aapki key
3. Repo → **Actions → Build test APK → Run workflow**
4. Build khatam hone par neeche **Artifacts** se `romantic-girlfriend-test-apk` download karein, unzip kar ke APK phone par install karein.

> Secret na ho to app **Demo mode** mein banegi (UI test hoga, jawab pehle se likhe hue).

## 2) Apne computer par chalana
```bash
git clone https://github.com/Syedhunainshah233/romantic-girlfriend-ai.git
cd romantic-girlfriend-ai
flutter create --org com.romanticgf --project-name romantic_girlfriend_ai --platforms android .
flutter pub get
flutter run --dart-define=GEMINI_API_KEY=AAPKI_KEY
```
`flutter create` sirf `android/` folder banata hai, aap ka code nahi badalta.
Release APK mein internet chalane ke liye `android/app/src/main/AndroidManifest.xml` mein `<application` se upar ye line zaroor ho:
```xml
<uses-permission android:name="android.permission.INTERNET"/>
```

## ⚠️ Play Store se pehle zaroori kaam
- [ ] **API key app ke andar na rakhein.** Abhi ye sirf testing ke liye hai. APK se key nikali ja sakti hai. Live karne se pehle ek chhota backend (Firebase Cloud Functions / Cloudflare Worker) banayein jo Gemini ko call kare.
- [ ] Reports abhi phone mein save hoti hain. Inhein apne server / Firebase par bhejein taa ke aap review kar sakein.
- [ ] Privacy Policy page banayein aur Play Console mein link dein.
- [ ] Data Safety form: "chat messages Google Gemini ko bheje jaate hain" zaroor batayein.
- [ ] Target audience: **18+** (Play Console), app ke andar 20+ check pehle se hai.
- [ ] Safety filter ko Roman Urdu ke naye words ke saath test kar ke `safety_filter.dart` mein add karte rahein.
- [ ] Girls ki tasveerein lagani hon to sirf AI-generated / licensed, decent kapdon mein, aur sab adult dikhein. Kisi asli larki / actress ki photo nahi.
- [ ] Store listing mein "sexy / hot / 18+ / naughty" jaise words na likhein.
- [ ] Reviewer ke liye app mein koi paywall na ho (ya test account dein).
