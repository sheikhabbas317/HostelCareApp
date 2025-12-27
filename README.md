# HostelCare App

A secure, user-centered SwiftUI-based mobile application that enables hostel residents to submit, track, and manage accommodation service complaints through a structured digital ticketing system with anonymity support, real-time status monitoring, and role-based administrative oversight.

## Features

### For Residents
- **Submit Complaints**: Report issues with detailed descriptions, categories, and optional images
- **Anonymous Submission**: Option to submit complaints anonymously
- **Track Status**: Real-time status tracking with timeline view
- **Dashboard**: View statistics and recent complaints
- **Search & Filter**: Find complaints by status, category, or search terms

### For Managers & Admins
- **All Resident Features** plus:
- **View All Complaints**: Access all complaints from all residents
- **Update Status**: Change complaint status (Submitted, Under Review, Assigned, In Progress, Resolved)
- **Dashboard Analytics**: Comprehensive statistics and resolution rates
- **Role-Based Access**: Different views for Managers and Admins

## Architecture

This app follows the **MVVM (Model-View-ViewModel)** architecture pattern for clean code separation and maintainability.

### Project Structure
```
HostelCareApp/
├── App/                    # App lifecycle & configuration
├── Core/                   # Shared resources
│   ├── Constants/          # App constants
│   ├── Extensions/         # Swift extensions
│   ├── Theme/             # App theming
│   └── Utilities/         # Utility classes
├── Models/                 # Data models
├── Services/              # Business logic & data services
├── ViewModels/            # ViewModels for MVVM
│   ├── Auth/
│   ├── Complaint/
│   └── Admin/
└── Views/                 # SwiftUI views
    ├── Auth/
    ├── Complaint/
    ├── Admin/
    ├── Components/
    └── Root/
```

## Getting Started

### Requirements
- iOS 15.0+
- Xcode 14.0+
- Swift 5.7+

### Installation
1. Clone the repository
```bash
git clone https://github.com/sheikhabbas317/HostelCareApp.git
cd HostelCareApp
```

2. Open the project in Xcode
```bash
open HostelCareApp.xcodeproj
```

3. Build and run the project

### Demo Credentials

**Login:**
- Email: Any email address
- Password: `password`
- Role: Select Resident, Manager, or Admin

**Sign Up:**
- **Resident**: Fill in basic information
- **Manager**: Requires 6-digit Manager ID (Demo IDs: 123456, 654321, 111111)
- **Admin**: Requires 6-digit Admin ID (Demo IDs: 000000, 999999, 888888)

## Key Features Implementation

### Authentication
- Role-based authentication (Resident, Manager, Admin)
- Secure login and signup
- Session management

### Complaints Management
- Create, read, and update complaints
- Status tracking with timeline
- Category-based organization
- Image upload support (UI ready, backend integration pending)
- Anonymous complaint submission

### User Interface
- Modern, clean SwiftUI design
- Gradient backgrounds and card-based layouts
- Smooth animations and transitions
- Accessible and responsive design
- Dark mode support (inherited from system)

## Technologies Used

- **SwiftUI**: Modern declarative UI framework
- **Combine**: Reactive programming for data binding
- **MVVM Architecture**: Clean code separation
- **Mock Services**: Currently using mock data (ready for Firebase integration)

## Future Enhancements

- [ ] Firebase Authentication integration
- [ ] Firestore database integration
- [ ] Firebase Storage for image uploads
- [ ] Push notifications
- [ ] Real-time updates
- [ ] Advanced analytics
- [ ] Export reports
- [ ] Multi-language support

## Contributing

Contributions are welcome! Please feel free to submit a Pull Request.

## License

This project is licensed under the MIT License - see the LICENSE file for details.

## Author

Muhammad Abbas

## Acknowledgments

- Designed and developed for hostel management and resident complaint tracking
- Built with SwiftUI best practices
- User-centered design approach

