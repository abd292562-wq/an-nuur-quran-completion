# App-ka iPhone-nada dhabta ah ku rakib (TestFlight)

Mac looma baahna: GitHub ayaa app-ka dhisa, saxiixa oo Apple u dira. Tallaabooyinka 1–4 hal mar ayaa la sameeyaa. Waxaa samayn kara milkiilaha akoonka Apple Developer (*Account Holder*).

Furaha Apple sheeko, email ama koodh **marnaba ha ku qorin**. Meesha keliya ee uu galo waa GitHub Secrets.

## 1. Bundle ID-ga diiwaan geli

1. Fur <https://developer.apple.com/account/resources/identifiers/list> oo taabo **+**.
2. **App IDs** > *Continue* > **App** > *Continue*.
3. *Description*: `An-Nuur Quran`. Dooro **Explicit**, kuna qor: `com.annuuronline.anNuurQuran`
4. *Capabilities* waxba ha ka calaamadin. *Continue* > **Register**.

Magacan lama beddeli karo marka nooca ugu horreeya la diro.

## 2. App-ka App Store Connect ku abuur

1. Fur <https://appstoreconnect.apple.com/apps>, taabo **+** > **New App**.
2. Buuxi:
   - *Platforms*: **iOS**
   - *Name*: `An-Nuur Quran` (haddii la haysto mid kale dooro; kan iPhone-ka ka muuqda ma beddelayo)
   - *Primary Language*: English (haddii Soomaali aanay liiska ku jirin)
   - *Bundle ID*: kii tallaabada 1
   - *SKU*: `an-nuur-quran`
   - *User Access*: **Full Access**
3. **Create**.

Haddii **+** aanu shaqaynayn, qaybta *Business* ka aqbal heshiiska cusub ee Apple.

## 3. Furaha API samee

1. App Store Connect > **Users and Access** > **Integrations** > **App Store Connect API**.
2. Markii ugu horreysay: **Request Access** taabo oo aqbal shuruudaha.
3. **Team Keys** > **Generate API Key** (ama **+**). *Name*: `GitHub`. *Access*: **Admin**.
4. **Download API Key** taabo. Faylka `AuthKey_….p8` hal mar oo keliya ayaa la soo dejin karaa: meel ammaan ah ku kaydi.
5. Isla bogga ka koobi **Issuer ID** (liiska dushiisa) iyo **Key ID** (safka furaha).

*Admin* waa loo baahan yahay si Apple shahaadada saxiixa iskeed u samayso. Waa fure awood badan: haddii uu lunto ama aanad u baahnayn, isla boggaas **Revoke** kaga dhig.

## 4. Furayaasha GitHub geli

Repo-ga > **Settings** > **Secrets and variables** > **Actions** > **New repository secret**. Saddex jeer:

| Name | Secret |
|---|---|
| `ASC_ISSUER_ID` | Issuer ID |
| `ASC_KEY_ID` | Key ID |
| `ASC_KEY_P8` | Faylka `.p8` ku fur Notepad, wax walba koobi: laga bilaabo `-----BEGIN PRIVATE KEY-----` ilaa `-----END PRIVATE KEY-----` |

Repo furan xitaa secrets cidna ma arki karto, GitHub-na mar dambe kuma tusayo.

## 5. Dir

Repo-ga > **Actions** > **iPhone** > **Run workflow** > calaamadi **TestFlight u dir** > **Run workflow**.

Marka hore furayaasha ayaa la hubiyaa. Haddii wax khaldan yihiin, bogga natiijada ayaa si cad u sheegaya.

## 6. iPhone-ka ku rakib

Apple ayaa marka hore nooca hubisa, kadibna wuxuu ka soo muuqdaa App Store Connect > app-ka > **TestFlight**.

1. **Internal Testing** > **+** > magac kooxeed qor > **Create**.
2. **Invite Testers**: dooro dadka. Waa in ay horeba ugu jiraan *Users and Access* (ugu badnaan 100).
3. iPhone-ka ku rakib app-ka **TestFlight** ee Apple, martiqaadka aqbal, kadib **Install**.

Nooc kasta 90 maalmood ayuu shaqeeyaa. Ardayda ka baxsan kooxda (*External Testing*, ilaa 10,000) Apple ayaa marka hore nooca ugu horreeya dib u eegaysa.

## Ka hor App Store

- **Ruqsadda codka:** hubi in ruqsaddaadu dabooshay duubista Sheekh Al-Xusari iyo faafinteeda. Apple way weydiin kartaa.
- App-ku iPad-kana wuu u shaqeeyaa, markaa App Store wuxuu rabaa sawirro iPhone iyo iPad labadaba.
- *App Privacy*: app-ku xog ma ururiyo, internet-na ma isticmaalo ("Data Not Collected").
- `ITSAppUsesNonExemptEncryption` waa `false`: app-ku sir-gelin (encryption) ma isticmaalo, markaa Apple mar kasta ma weydiinayso.
