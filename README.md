# Software Hub

Software Hub is a Qt 6 / C++ Windows desktop client with a FastAPI account and licence website.

## Features

- macOS-inspired window chrome and a black/white interface.
- Products and Settings tabs in a left sidebar.
- User registration and sign-in.
- Customer product library with licence key, status, duration and remaining time.
- Licence terms: 1 day, 1 week, 1 month, 3 months, 6 months, 1 year, 2 years and lifetime.
- Developer website console for creating products and issuing single-use keys.
- Developer uploads one ZIP release for each product.
- When a customer redeems a key, the desktop client automatically downloads that product ZIP to the Windows Downloads folder if it has been uploaded. The website dashboard also provides a download link.
- Download endpoints verify the signed-in account owns an unexpired licence for that product.
- One central hosted website can serve every customer. Customer PCs do not run their own licensing server.

## Choose how to run it

### Local testing only

Use `server/run_windows.bat` to run the server locally at `http://127.0.0.1:8000`. This is for development on your own computer only. Other customers cannot access your localhost address.

### Public website for customers (recommended)

Read [DEPLOY_ONLINE.md](DEPLOY_ONLINE.md). The included `render.yaml` is a Render deployment Blueprint. Deploy the server once to get a public HTTPS website URL. Then build the desktop client and enter that URL when `build_windows.bat` asks for the licensing website URL. All customers then share the same site, users, products, keys and package downloads.

The actual public URL is assigned by your hosting provider after you deploy. It cannot be created from this source ZIP alone; you must connect the repository to your own hosting account and complete the secret setup.

## Build the Windows client

Requirements:

- Visual Studio 2022 with Desktop development with C++.
- Qt 6 MSVC 2022 64-bit including Widgets and Network.
- CMake 3.21 or newer, or the matching Qt kit's `qmake.exe` as an automatic fallback.

Run `build_windows.bat`, provide the Qt kit folder (the folder containing `bin\\windeployqt.exe`) and enter your public website URL. The builder writes `server_url.txt` next to `SoftwareHub.exe`. Distribute the full output folder so the Qt DLLs and URL configuration stay with the app.

The C++ source is in `client/src/main.cpp`; qmake project is `client/SoftwareHub.pro`; CMake project is `client/CMakeLists.txt`.

## Developer workflow

1. Deploy the website once and sign in as the configured `developer` account.
2. Open `/admin`.
3. Create a product.
4. Upload that product's ZIP release in the Products and downloads table.
5. Generate a one-time key with the duration you want.
6. Give the key to the customer. When they redeem it in the desktop app, the ZIP downloads automatically if one is attached.

## Important

- The hosted service stores its SQLite database and package ZIPs on the configured persistent disk.
- A fresh hosted deployment has a separate database from any existing local installation. Local accounts and keys do not automatically move to the cloud.
- Back up the database, package folder and `LICENSE_ENCRYPTION_KEY` securely.
- Never upload `.env`, `deployment_secrets.txt`, local database files or private deployment credentials to GitHub.
- This starter project should be security-reviewed and extended (for example email verification, password reset, rate limiting, audit logging, ZIP malware scanning and backup testing) before commercial use.
