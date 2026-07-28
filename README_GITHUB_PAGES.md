# Analog Lab GitHub Pages

## 1. Önce düzenleyin

`docs/assets/config.js` içinde yalnızca şu iki değeri değiştirin:

```js
githubUsername: "GITHUB_KULLANICI_ADINIZ",
supportEmail: "DESTEK_EPOSTANIZ",
```

## 2. Repository'ye ekleyin

`docs` klasörünü proje köküne kopyalayın. Ardından:

```powershell
git add docs
git commit -m "docs: publish Analog Lab privacy and support pages"
git push
```

## 3. GitHub Pages'i açın

Repository → Settings → Pages → Build and deployment:

- Source: Deploy from a branch
- Branch: main
- Folder: /docs

## 4. Yayın adresleri

```text
https://KULLANICI_ADI.github.io/analog-lab/privacy-policy.html
https://KULLANICI_ADI.github.io/analog-lab/support.html
```

## 5. Uygulama URL'leri

`app_links.dart.example` içindeki kullanıcı adını değiştirin. Projede zaten
`app_links.dart` varsa yalnız URL sabitlerini aktarın.

## 6. Play Console

Privacy Policy URL alanına gizlilik sayfasını; website/support alanına destek
sayfasını girin.

## 7. Doğruluk

Metinler şu davranışlara göre hazırlanmıştır: hesap, reklam ve analytics yok;
fotoğraflar sunucuya yüklenmiyor; işleme cihazda; taslaklar yerel; kamera
isteğe bağlı; metadata tercihleri kullanıcı tarafından yönetiliyor. Bu
davranışlardan biri değişirse politika da güncellenmelidir.
