# FreshCart 🛒

![Flutter](https://img.shields.io/badge/Flutter-02569B?style=for-the-badge&logo=flutter&logoColor=white)
![Firebase](https://img.shields.io/badge/firebase-ffca28?style=for-the-badge&logo=firebase&logoColor=black)
![GetX](https://img.shields.io/badge/GetX-FF0000?style=for-the-badge&logo=dart&logoColor=white)
![Cloudinary](https://img.shields.io/badge/Cloudinary-3448C5?style=for-the-badge&logo=Cloudinary&logoColor=white)

**FreshCart** is a comprehensive, full-featured E-commerce application built with Flutter. It offers a seamless shopping experience for users, complemented by a robust and intuitive admin panel for managing the store's operations, products, and orders.

## ✨ Features

### 🛍️ For Users
*   **Authentication:** Secure Login, Sign Up, Email Verification, and Password Reset.
*   **Product Browsing:** View a rich catalog of products with detailed screens.
*   **Shopping Cart:** Easily add, remove, and manage products in the cart.
*   **Checkout & Orders:** Streamlined checkout process and comprehensive order history tracking.
*   **User Profile:** Manage user details and account settings.

### 🛡️ For Admins
*   **Admin Dashboard:** High-level overview of store performance and quick actions.
*   **Product Management:** Add new products, manage existing inventory, and upload product images using Cloudinary.
*   **Order Management:** Track, manage, and fulfill user orders efficiently.

## 🛠️ Tech Stack

*   **Frontend:** [Flutter](https://flutter.dev/) - For building beautiful, natively compiled applications for mobile, web, and desktop from a single codebase.
*   **Backend as a Service (BaaS):** [Firebase](https://firebase.google.com/) 
    *   **Firebase Authentication:** For secure user sign-in and identity management.
    *   **Cloud Firestore:** Flexible, scalable NoSQL cloud database to store and sync data for client- and server-side development.
*   **State Management & Routing:** [GetX](https://pub.dev/packages/get) - An extra-light and powerful state management solution for Flutter.
*   **Media Hosting:** [Cloudinary SDK](https://cloudinary.com/) - Used for efficient uploading, storing, and delivering of product images.

## 🚀 Getting Started

### Prerequisites

Ensure you have the following installed on your local machine:
*   [Flutter SDK](https://flutter.dev/docs/get-started/install) (Version 3.0.0 or higher)
*   [Dart SDK](https://dart.dev/get-dart)
*   An IDE like [Android Studio](https://developer.android.com/studio) or [VS Code](https://code.visualstudio.com/) with Flutter plugins installed.
*   A Firebase Account and a Cloudinary Account.

### Installation

1.  **Clone the repository:**
    ```bash
    git clone https://github.com/talhak739/FreshCart.git
    cd FreshCart
    ```

2.  **Install dependencies:**
    ```bash
    flutter pub get
    ```

3.  **Firebase Configuration:**
    *   Create a new project in the [Firebase Console](https://console.firebase.google.com/).
    *   Enable Firebase Authentication (Email/Password) and Cloud Firestore.
    *   Register your iOS and Android apps in the Firebase project and download the `google-services.json` (for Android) and `GoogleService-Info.plist` (for iOS) files.
    *   Place them in their respective directories (`android/app/` and `ios/Runner/`).
    *   Alternatively, use the FlutterFire CLI to configure Firebase:
        ```bash
        flutterfire configure
        ```

4.  **Cloudinary Configuration:**
    *   Ensure your Cloudinary API keys and cloud name are properly set up in the environment variables or configuration files as required by the `cloudinary_sdk`.

5.  **Run the application:**
    ```bash
    flutter run
    ```

## 🔒 Security Note

This repository has been configured to ignore sensitive files such as `.env`, `.keystore`, and configuration files containing private keys. Always ensure that you **never** commit your API keys, Firebase credentials, or any other sensitive data to public repositories.

## 🤝 Contributing

Contributions, issues, and feature requests are welcome! Feel free to check the [issues page](https://github.com/talhak739/FreshCart/issues).

## 📝 License

This project is licensed under the MIT License - see the LICENSE file for details.

---
*Built with ❤️ using Flutter.*
