# Bubblist: account system setup (Supabase + Netlify)

Ei folder e puro website ache. Login, registration, cloud sync, invite link sob ready. Apnake shudhu 2 ta free service e account khulte hobe: **Supabase** (user data) ar **Netlify** (live link). Kono code likhte hobe na.

Time lagbe: prai 15 minute.

---

## Step 1: Supabase project banan

1. `supabase.com` e jan, sign up korun (free).
2. **New project** chapun. Nam: `bubblist`. Database password ekta strong deen (khata e likhe rakhun). Region: **Singapore** (Bangladesh er kache).
3. 1-2 minute opekkha korun, project ready hobe.

## Step 2: Database setup (1 ta copy-paste)

1. Supabase e baam pashe **SQL Editor** → **New query**.
2. Ei folder er `supabase.sql` file ta kholen, **sob text copy** kore oikhane paste korun.
3. **Run** chapun. "Success" dekhale thik ache.

Eta duita table banay (profiles, user_state), proti user shudhu nijer data dekhte pare, ar "Delete my account" ar "Friends who joined" kaj korar function-o boshay.

## Step 3: Login settings

**Authentication → Providers → Email:** on thakbe (default). "Confirm email" on rakhun, tahole fake email diye keu sign up korte parbe na.

**Authentication → URL Configuration:** (live link paoar por eta korben, Step 5 er pore)
- **Site URL:** apnar live link, jemon `https://bubblist-xyz.netlify.app`
- **Redirect URLs:** ekoi link ta add korun.

## Step 4: Duita key config.js e boshan

1. Supabase e **Project Settings → API**.
2. **Project URL** copy korun.
3. **anon public** key copy korun.
4. Ei folder er `config.js` kholen (Notepad e hobe). Duita ta quote er moddhe boshan:

```js
SUPABASE_URL: 'https://xxxxxxxx.supabase.co',
SUPABASE_ANON_KEY: 'eyJhbGciOi...',
```

Save korun.

Shotorkota: **service_role key kokhono ekhane boshaben na.** Shudhu `anon public` key. Anon key public hole shomoshya nei, karon supabase.sql er rules diye data surokkhito.

## Step 5: Live link (Netlify)

1. `app.netlify.com/drop` e jan (account khulte hobe, free).
2. Pura folder ta oikhane drag kore felun.
3. Link pabenn, jemon `https://bubblist-xyz.netlify.app`.
4. Ekhon Step 3 er **Site URL** ta ei link diye update korun.

Config bodle abar folder drag kore upload korun.

## Step 6: Test korun

1. Link kholen. Sundor sign-up screen dekhben.
2. Nijer email diye account banan, email e confirmation link ashbe, click korun.
3. Login korun. Task add korun.
4. Onno device e (ba incognito e) login korle ekoi task dekhben.

---

## User data kothay dekhben

Supabase e:
- **Authentication → Users:** ke ke sign up korechhe.
- **Table Editor → profiles:** nam, email, kokhon sign up, tips email e raji kina (`marketing_opt_in`), ke invite korechhe (`referred_by`).
- Table er upore **Export** diye CSV download kora jay.

`supabase.sql` er sheshe kichu ready query ache (koyjon sign up, protidin koyjon, ke shobcheye beshi invite korechhe).

## Shotorkota ar niyom (khub joruri)

**1. Email limit.** Supabase er default email service e ghontay khub kom email pathay. Prothom 10-20 jon er jonno cholbe, kintu user barle sign up e confirmation email jabe na. Launch er age ekta custom email service jure din (Resend ba Brevo, duto-te free plan ache): **Project Settings → Authentication → SMTP Settings**.

**2. Privacy Policy.** `privacy.html` ekta template. `[square bracket]` er jaygagulo apnar nam, email, tarikh diye bhorun. Jara apnar app e email deye, tader tothyo shongroho korchen, tai ei policy shotti hote hobe. Launch er age ekjon lawyer ke dekhiye nin.

**3. Tips email pathate gele.** Shudhu oder-ke pathan jader `marketing_opt_in = true`. Prottek email e unsubscribe link rakhun.

**4. Backup.** Supabase free plan e automatic backup nei. Mone mone user barle paid plan ba nijer export rakhun.

## Growth feature gulo

- **Invite link:** proti user er Account menu te "Invite friends" ache. Link e `?ref=code` thake, jeta notun user er `referred_by` e save hoy. Oi user der "Friends who joined" counter bare.
- **Sign-up screen e game:** bubble pop kora jay, tai visitor ra sign up er age-i app er moja pay.
- **Account menu:** Download my data, Log out, Delete account (user nijei korte pare).

## Ekhono nei: app bondho thakleo push notification

Eta ekta alada server kaj (Web Push + scheduled function). Ekhon bondho thakle alert pete user ra "Save to calendar (.ics)" use korte pare. Real push chaile bolben, ami Supabase Edge Function diye alada step hishebe baniye debo.
