# Releasing ZuvioKids on Google Play

App ID: `com.zuvio.kids` (permanent after the first upload). Version: `2.0.0+2`.
For every later upload, raise the number after `+` in `pubspec.yaml`.

## 1. Test first

    cd ~/Desktop/Private/ZuvioKids/zuvio_kids
    flutter clean
    flutter pub get
    flutter analyze
    flutter test
    flutter run --release

Remove the old copy from the phone first; the new app ID installs separately.
Try it in airplane mode: the rounded font and all sounds must still work. The
voice needs an English voice installed on the phone.

## 2. Create the upload key (once)

    bash android/create_upload_key.sh

It asks for your name and a password that you choose. It then creates
`~/zuviokids-upload.jks` and `android/key.properties`.

Back up the `.jks` file and its password somewhere safe, away from this Mac, and
never share them. `android/.gitignore` already keeps both out of version control.

## 3. Build

    flutter build appbundle --release

Upload `build/app/outputs/bundle/release/app-release.aab`. If Play says it was
signed in debug mode, `key.properties` is missing or in the wrong folder.

## 4. Store listing

**App name:** ZuvioKids: Learn & Play

**Short description:**
Letters, numbers, shapes, colors and animal sounds for Pre-KG, LKG and UKG.

**Full description:**

ZuvioKids makes first learning feel like play. A friendly animal reads every
instruction out loud, so children can play before they can read.

- Adventure Path: 15 small steps with odd one out, patterns, first letters,
  which has more and matching pairs. Each step opens the next
- Alphabet: hear, trace and match letters
- Numbers: count, trace and revise
- Shapes and colors: find, match and paint
- Animals: 20 animals with sounds and names
- Puzzles: match pictures to their shadows
- Listen & Play: find, count and say it out loud
- Win stars, trophies and 20 animal stickers

Made for Pre-KG, LKG and UKG. No ads, no sign-in, and no internet needed. Menus
in English and Malayalam, with an English voice.

Giraffe sound: "Girafe-En train de manger+amb oiseaux" by roubignolle,
freesound.org/s/35143, CC BY 4.0 (creativecommons.org/licenses/by/4.0), trimmed.

**Images:** icon `PlayStore_icon_512.png`, banner `PlayStore_banner_1024x500.png`,
and real phone and tablet screenshots that you take from the running app.

**What's new (2.0.0):**
New Adventure Path! 15 small steps with five new kinds of learning game, from
matching pairs to patterns. Finish a step to win stars and open the next one.

## 5. App content answers in Play Console

Check each one yourself; you are responsible for them.

| Question | Answer that matches the app today |
|---|---|
| Privacy policy | Link to your public copy of `privacy_policy.html` |
| Ads | No |
| App access | Everything is available without sign-in |
| Target audience | Ages 5 and under. Add 6-8 only if you want to |
| Data safety | No data collected, no data shared |
| Advertising ID | Not used |
| Content rating | Fill in the questionnaire: no violence, chat or purchases |

## 6. Privacy policy

The policy is `store_assets/privacy_policy.html`. Put it on a public web page
(not a PDF) and add the link in Play Console under App content > Privacy policy.
Google also requires the policy, or a link to it, inside the app.

Update it if the app ever adds ads, accounts, analytics or online features.
