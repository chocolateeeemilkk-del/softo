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


