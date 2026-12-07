WalletWave 💰
Personal Finance & Smart Budget Tracker built with Flutter.
WalletWave is a personal finance application that helps users manage their income, expenses, transactions, and monthly budgets through a simple and user-friendly interface.
Features
Week 1 – Dashboard
• Balance Dashboard.
• Total Income and Expenses.
• Transaction List.
• Automatic Balance Calculation.
Week 2 – Transaction Management
• Add new transactions.
• Edit existing transactions.
• Delete transactions.
• Undo deleted transactions.
• Different colors for income and expenses.
Week 3 – Local Database & Monthly View
• Local data storage using Hive.
• TransactionRepository for database operations.
• Data persistence after closing and reopening the app.
• Monthly transaction filtering.
• Monthly income, expenses, and balance calculations.
• Loading, empty, and error states.
Week 4 – Advanced Features
• State management using Provider and ChangeNotifier.
• TransactionProvider with ChangeNotifierProvider.
• Reactive UI updates using context.watch and context.read.
• Financial insights using fl_chart pie charts.
• Monthly budget management.
• Budget persistence using SharedPreferences.
• Light and Dark themes.
• Persistent theme preferences.
• Custom WalletWave application icon.
• Release APK generation.
Technologies
• Flutter
• Dart
• Provider
• ChangeNotifier
• Hive
• Hive Flutter
• SharedPreferences
• fl_chart
• intl
Getting Started
• Clone the repository:
git clone https://github.com/malakalgalal93-bot/walletwave.git 
• Open the project folder:
cd walletwave 
• Install dependencies:
flutter pub get 
• Run the application:
flutter run 
Screenshots
Week 1 – Dashboard

Week 2 – Transaction Management

Week 3 – Monthly View

Week 4 – Advanced Features
Financial Insights

Monthly Budget

Dark Mode

Light Mode

Build Release APK
To generate the release APK:
flutter build apk --release 
APK output:
build/app/outputs/flutter-apk/app-release.apk
Project Status
Week 1 – Week 4: Completed
WalletWave includes transaction management, local database storage, Provider state management, financial insights, monthly budgets, and persistent light and dark themes.
Developer
WalletWave – Flutter Project