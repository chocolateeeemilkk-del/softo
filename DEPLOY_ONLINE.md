# Publish Software Hub online (one shared website for every customer)

## The intended setup

Use **one hosted Software Hub website + licensing API + shared persistent data disk**. Customers do not install or start the server. They all visit the same public URL, create accounts there or in the desktop app, redeem keys, and download the ZIP attached to each product.

The desktop application is a separate Windows program. When you build it, enter the public HTTPS website URL; the builder writes that URL beside the executable in `server_url.txt`. Distribute the executable, its Qt runtime files, and this small `server_url.txt` file together.

## Hosting target: Render

This repository includes a root-level `render.yaml` Blueprint for a Render web service. Render gives each web service a public `onrender.com` URL, and supports custom domains. The blueprint binds the FastAPI service to Render's public port and stores the SQLite database plus uploaded product ZIPs under `/var/data` on a persistent disk. Render's persistent disks are attached to a single service instance, so this deployment is intentionally a single-instance setup. Check the current service and disk costs in Render before deploying.

Useful official documentation:

- Render [Web Services](https://render.com/docs/web-services)
- Render [Blueprint YAML reference](https://render.com/docs/blueprint-spec)
- Render [Automatic deploys](https://render.com/docs/deploys)
- Render [Environment variables and secrets](https://render.com/docs/configure-environment-variables)

## Deploy once

1. Extract this ZIP on your PC.
2. Create a **private GitHub repository** and upload the contents of this project to the repository root. The `render.yaml` file must be at the root. Do not upload `server/.env`, `server/data`, `server/.venv`, `server/deployment_secrets.txt`, or any generated secrets. The `.gitignore` rules exclude these paths.
3. In the project, open `server` and double-click `generate_deploy_secrets.bat`. It creates `server/deployment_secrets.txt`. Keep that file private. You will copy its `ADMIN_PASSWORD` and `LICENSE_ENCRYPTION_KEY` into Render. The developer username is `developer`.
4. Sign in to Render, choose **New → Blueprint**, connect the private GitHub repository and select the root `render.yaml` file.
5. When Render asks for secret values, enter the `ADMIN_PASSWORD` and `LICENSE_ENCRYPTION_KEY` from `deployment_secrets.txt`. The Blueprint generates `APP_SECRET_KEY`. Leave `DATA_DIR` as `/var/data`.
6. Deploy the Blueprint and wait for the service to report **Live**. Render will show the public website URL, for example `https://your-service-name.onrender.com`. Use the exact URL assigned in your dashboard; do not use the example URL.
7. Open `https://YOUR-SERVICE.onrender.com/api/health`. It should return JSON with `"ok": true`. Then open `https://YOUR-SERVICE.onrender.com/` to see the public account website.
8. Open `https://YOUR-SERVICE.onrender.com/login` and sign in as `developer` using the `ADMIN_PASSWORD` from `deployment_secrets.txt`. Open `/admin` to manage products and licences.

This creates one shared account database. New customer accounts, products, keys and redemptions are stored centrally. Do not run `server/run_windows.bat` for customers; that launcher is only for local development/testing.

## Attach a downloadable ZIP to each product

1. In `/admin`, create a product such as `Nexora`.
2. In the Products and downloads table, use **Upload / replace ZIP** and select the release ZIP for that product.
3. Generate a licence key for that product and choose its duration.
4. Give the key to the customer. When they redeem it in the desktop app, the app automatically downloads the attached ZIP to their Windows Downloads folder. If the product ZIP has not yet been uploaded, the app tells them so. In the website dashboard, the customer also sees a **Download ZIP** link.
5. The server checks account ownership and licence expiry each time a package is downloaded. Customers cannot download another account's package by changing the product ID.

Product archives are stored under `/var/data/packages` on the persistent disk, not in the Git repository. The default upload size limit is 500 MiB per ZIP. Check available disk capacity before uploading multiple large packages. You can change the limit with the `MAX_PACKAGE_BYTES` environment variable, but the persistent disk must have enough free space for all releases.

## Build the Windows desktop client for your hosted website

1. On a PC with Visual Studio 2022 Desktop development with C++, Qt 6 MSVC 2022 64-bit (Widgets + Network), and either CMake or qmake, run `build_windows.bat`.
2. At the website URL prompt, paste your real Render URL, including `https://`, for example `https://your-service-name.onrender.com`.
3. Complete the build. The builder creates `SoftwareHub.exe` and writes `server_url.txt` beside it.
4. Distribute the complete output folder, not just the EXE. It contains the Qt runtime DLLs and the server URL configuration. Customers do not need Python, Qt, CMake, Visual Studio or a local server.

If you already built the client, create or edit `server_url.txt` in the same folder as `SoftwareHub.exe` and put only the public HTTPS URL on the first line. In Settings, users can also change the URL manually. An existing saved Settings value takes precedence over the sidecar default; change Settings to switch an already-used installation to the hosted server.

## Important migration and security notes

- Your current local `server/data/licenses.sqlite3` is separate from the new hosted database. A fresh Render deployment starts with an empty database and a new developer account. Existing local accounts, generated keys and products are not copied automatically. Keep the local project data as a backup; do not overwrite it while the hosted setup is being tested.
- Keep `ADMIN_PASSWORD`, `APP_SECRET_KEY`, and especially `LICENSE_ENCRYPTION_KEY` private and backed up securely. Do not commit `deployment_secrets.txt` or these values to GitHub.
- Do not change `LICENSE_ENCRYPTION_KEY` after customers have redeemed keys; existing encrypted licence keys depend on it.
- Back up `/var/data`, including `licenses.sqlite3` and `packages/`, before changing hosting providers or storage configuration.
- This is a starter licensing portal, not a fully hardened commercial identity and distribution platform. Before taking payments or selling high-value licences, add email verification, password reset, rate limiting, audit logging, backup/restore testing, malware scanning of uploaded release ZIPs, and published terms/privacy information.
- A licence check in a desktop application can be patched by a determined attacker. Keep sensitive product logic server-side where practical and do not place private signing keys or server secrets in the client.
