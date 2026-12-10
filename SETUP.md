# Thought Record (US test): setup guide

Ye tumhare personal app ki alag copy hai. Iska apna GitHub repo aur apna Supabase project hoga, toh tumhara personal app aur data untouched rahega.

## Kya badla hai (personal app ke mukable)

- `index.html` ab **landing page** hai. App `app.html` par hai.
- Naya **Self-Compassion** tool (pehla tab): situation → inner critic → emotions → "who else feels this" → "friend ko kya bolte" → "khud se kehna" → next step → harshness rating.
- Tabs: Self-Compassion, Thought Record, Journal, Behavioural Experiment, Achievement vs Image. (Anxiety & Fear, Others' Approval, "Import backup" hata diye.)
- **Safety:** har screen par 988 line, aur agar entry mein self-harm waale words hain toh crisis resources ka card dikhta hai. Ye check sirf user ke device par hota hai.
- **Retention tracking:** jis din user kuch save karta hai, `activity` table mein sirf **date + source** jaati hai. Content kabhi nahi.
- **Source tagging:** `?src=reddit_ad` jaisa link landing se app tak jaata hai aur save hota hai.
- `privacy.html` aur `terms.html`.
- Encryption bilkul pehle jaisa hai: entries user ke device par encrypt hoti hain, tum unhe nahi padh sakte.

## Setup steps

### 1. Naya Supabase project
1. supabase.com par **New project** banao (region: US East, kyunki users US ke hain).
2. **SQL Editor** mein `supabase-schema.sql` poora paste karke Run karo.
3. **Settings → API** se `Project URL` aur `publishable key` copy karo.

### 2. Custom SMTP (zaroori, warna US users ko signup email nahi jaayega)
1. Resend ya Brevo par account banao. Ek domain verify karna best hai (domain ~$10/saal), warna emails spam mein ja sakti hain.
2. Supabase → **Authentication → Emails → SMTP Settings** mein unki SMTP details daalo.
3. **Authentication → Rate Limits** mein email limit itni rakho ki ads ke din signups atkein nahi.

### 3. Placeholders bharo
| File | Kya badalna hai |
|---|---|
| `app.html` | `YOUR-PROJECT-REF` (2 jagah: top par Content-Security-Policy aur `SB_URL`) aur `YOUR-PUBLISHABLE-KEY` |
| `index.html`, `privacy.html`, `terms.html` | `YOUR-CONTACT-EMAIL` |
| `privacy.html`, `terms.html` | `YOUR-NAME`, `YOUR-DATE` |
| `privacy.html` | `YOUR-SUPABASE-REGION`, `YOUR-EMAIL-PROVIDER` |

### 4. GitHub Pages
1. GitHub par naya repo banao (jaise `thought-record-us`) aur saari files upload karo.
2. **Settings → Pages → Deploy from branch → main / root**.
3. Site banegi: `https://sunreetarora-bot.github.io/thought-record-us/`

### 5. Supabase Auth URLs
**Authentication → URL Configuration:**
- Site URL: `https://sunreetarora-bot.github.io/thought-record-us/app.html`
- Redirect URLs mein bhi yahi add karo.

### 6. Khud test karo (ads se pehle)
1. Phone par landing kholo → Start free → signup → email confirm → login → recovery code save karo.
2. Ek Self-Compassion entry save karo.
3. Supabase → Table Editor → `records` mein `data` column sirf ulta-pulta text (ciphertext) hona chahiye, aur `activity` mein aaj ki date.
4. Logout karke dobara login karo, entry dikhni chahiye.

## Ad links

- Reddit ad: `https://sunreetarora-bot.github.io/thought-record-us/?src=reddit_ad`
- Indie Hackers post: `...?src=ih_post`
- Reddit organic post: `...?src=reddit_post`

## Retention numbers

`supabase-schema.sql` ke end mein **RETENTION REPORT** query hai (comment mein). Uske `-- ` hata ke SQL Editor mein chalao. Har source ke liye ye milega: activated users, D1 return, D7 return, 2+ din, 3+ din.

Signup kiya par ek bhi entry nahi likhi, aise logon ke liye: `auth.users` count minus activated users.
