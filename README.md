# Sydney Adventures - Modern React.js Website

A modern, responsive website for Sydney Adventures Bus and Coach Hire, built with React.js and designed for both desktop and mobile devices.

## 🚌 About Sydney Adventures

Sydney Adventures is a premier party bus and coach hire service specializing in:
- **Hens & Bucks Parties** - Unforgettable celebrations
- **Birthday Parties** - Fun group celebrations  
- **Corporate Events** - Professional transport solutions
- **Tours** - Sydney sightseeing and destination tours
- **Golf Transport** - Specialized golf event services
- **University Services** - Student group transport
- **General Bus Hire** - Custom transportation needs

**Contact:** 0408 660 395  
**Website:** sydneyadventures.com.au

---

## 🛠️ Technology Stack

- **Frontend:** React.js 18+ with TypeScript
- **Styling:** CSS Modules + Global CSS Variables
- **Build Tool:** Create React App (CRA)
- **Deployment:** AWS (S3 + CloudFront)
- **Email Service:** AWS SES
- **Database:** SQLite (embedded)
- **Development OS:** Windows 10/11 with PowerShell

---

## 🖥️ Windows Development Setup

This project is designed and developed on Windows using PowerShell. Follow these steps to set up your development environment:

### Prerequisites

1. **Node.js** (v16 or higher)
   ```powershell
   # Check if Node.js is installed
   node --version
   npm --version
   
   # If not installed, download from https://nodejs.org/
   ```

2. **Git for Windows**
   ```powershell
   # Check if Git is installed
   git --version
   
   # If not installed, download from https://git-scm.com/download/win
   ```

3. **Visual Studio Code** (recommended)
   - Download from https://code.visualstudio.com/

### Installation (Windows PowerShell)

1. **Clone the repository:**
   ```powershell
   git clone https://github.com/[your-username]/sydney-adventures-app.git
   cd sydney-adventures-app
   ```

2. **Install dependencies:**
   ```powershell
   npm install
   ```

3. **Start development server:**
   ```powershell
   npm start
   ```

4. **Open in browser:**
   - Automatically opens at `http://localhost:3000`
   - Or manually navigate to the URL

### PowerShell Scripts

The project includes Windows-specific PowerShell scripts:

```powershell
# Development commands
npm run start          # Start development server
npm run build          # Build for production
npm run test           # Run tests
npm run eject          # Eject from CRA (use with caution)

# Environment Management
npm run env:dev        # Switch to development environment
npm run env:prod       # Switch to production environment
npm run env:current    # Show current environment
npm run env:switch     # Interactive environment switcher

# Custom PowerShell scripts
.\scripts\setup.ps1     # Initial project setup
.\scripts\deploy.ps1    # Deploy to AWS
.\scripts\switch-env.ps1 # Environment switcher
.\scripts\build-prod.ps1 # Production build with optimizations
```

---

## 📁 Project Structure

```
sydney-adventures-app/
├── public/
│   ├── index.html
│   ├── favicon.ico
│   └── assets/
│       ├── images/
│       │   ├── combined_banner_fixed.gif
│       │   └── logos/
│       └── icons/
├── src/
│   ├── components/
│   │   ├── Header/
│   │   │   ├── Header.tsx
│   │   │   ├── Header.module.css
│   │   │   └── Navigation.tsx
│   │   ├── Layout/
│   │   │   ├── Layout.tsx
│   │   │   ├── Sidebar.tsx
│   │   │   └── Layout.module.css
│   │   ├── Pages/
│   │   │   ├── Home/
│   │   │   ├── Services/
│   │   │   ├── Booking/
│   │   │   ├── Contact/
│   │   │   └── Gallery/
│   │   ├── UI/
│   │   │   ├── Button/
│   │   │   ├── Card/
│   │   │   ├── Form/
│   │   │   └── Modal/
│   │   └── Common/
│   │       ├── Footer/
│   │       └── Loading/
│   ├── hooks/
│   │   ├── useBooking.ts
│   │   ├── useContact.ts
│   │   └── useResponsive.ts
│   ├── services/
│   │   ├── api.ts
│   │   ├── aws-config.ts
│   │   └── email.ts
│   ├── styles/
│   │   ├── globals.css
│   │   ├── variables.css
│   │   └── responsive.css
│   ├── utils/
│   │   ├── constants.ts
│   │   ├── helpers.ts
│   │   └── validation.ts
│   ├── types/
│   │   ├── booking.ts
│   │   ├── services.ts
│   │   └── common.ts
│   ├── App.tsx
│   ├── App.css
│   └── index.tsx
├── scripts/
│   ├── setup.ps1
│   ├── deploy.ps1
│   └── build-prod.ps1
├── docs/
│   ├── DESIGN_SYSTEM.md
│   ├── DEPLOYMENT.md
│   └── API_DOCUMENTATION.md
├── .gitignore
├── .env.example
├── package.json
├── tsconfig.json
└── README.md
```

---

## 🎨 Design System

The website preserves the original Sydney Adventures brand identity while modernizing the user experience:

### Color Palette
- **Primary Blue:** `#1e3a8a` (Deep navy from banner)
- **Primary Orange:** `#f97316` (Vibrant orange from logo)
- **Sydney Harbor Blue:** `#0ea5e9` (Harbor inspiration)
- **Party Colors:** Purple, pink, red gradients for party sections

### Typography
- **Primary Font:** Inter (body text)
- **Heading Font:** Poppins (headings)
- **Display Font:** Fredoka One (party branding)

### Key Features
- **Left-justified navigation menu**
- **Responsive design** (mobile-first)
- **Existing header banner integration**
- **Party bus theme preservation**
- **Prominent phone number display**

---

## 📱 Responsive Design

- **Mobile:** < 480px - Stacked layout, hamburger menu
- **Tablet:** 481px - 768px - Adapted layout, collapsible sidebar
- **Desktop:** > 768px - Full layout with left sidebar navigation

---

## 🚀 Deployment

### AWS Deployment (Production)

1. **Configure AWS credentials:**
   ```powershell
   # Set environment variables in PowerShell
   $env:AWS_ACCESS_KEY_ID = "your-access-key"
   $env:AWS_SECRET_ACCESS_KEY = "your-secret-key"
   $env:AWS_REGION = "ap-southeast-2"  # Sydney region
   ```

2. **Build and deploy:**
   ```powershell
   npm run build
   .\scripts\deploy.ps1
   ```

### GitHub Pages (Development/Staging)

1. **Build for GitHub Pages:**
   ```powershell
   npm run build
   ```

2. **Deploy to GitHub Pages:**
   ```powershell
   # Using gh-pages package
   npm install --save-dev gh-pages
   npm run deploy
   ```

---

## 🧪 Development Commands (Windows PowerShell)

```powershell
# Start development server
npm start

# Run tests
npm test

# Build for production
npm run build

# Run tests with coverage
npm run test -- --coverage

# Lint code
npm run lint

# Format code
npm run format

# Type check
npm run type-check

# Bundle analyzer
npm run analyze

# Clean build directory
Remove-Item -Recurse -Force .\build\
```

---

## 📋 Features

### Current Features
- ✅ **Responsive Design** - Mobile and desktop compatible
- ✅ **Modern UI** - Clean, professional interface
- ✅ **Brand Preservation** - Original Sydney Adventures identity
- ✅ **Left Navigation** - Easy-to-use sidebar menu
- ✅ **Header Integration** - Existing banner and logo

### Planned Features
- 🔄 **Online Booking System** - Complete reservation system
- 🔄 **Payment Integration** - Credit card, PayPal, bank transfer
- 🔄 **Contact Forms** - Email integration with AWS SES
- 🔄 **Photo Gallery** - Service and vehicle showcases
- 🔄 **Customer Reviews** - Testimonials and ratings
- 🔄 **Google Maps** - Location and pickup points
- 🔄 **Social Media** - Integration with social platforms

---

## 🔧 Configuration

### Environment Variables

Create a `.env` file in the root directory:

```env
# App Configuration
REACT_APP_NAME=Sydney Adventures
REACT_APP_VERSION=1.0.0
REACT_APP_PHONE=0408660395
REACT_APP_EMAIL=info@sydneyadventures.com.au

# AWS Configuration (Production)
REACT_APP_AWS_REGION=ap-southeast-2
REACT_APP_S3_BUCKET=sydney-adventures-app
REACT_APP_CLOUDFRONT_DOMAIN=your-domain.cloudfront.net

# API Configuration
REACT_APP_API_BASE_URL=https://api.sydneyadventures.com.au
REACT_APP_BOOKING_ENDPOINT=/api/bookings
REACT_APP_CONTACT_ENDPOINT=/api/contact

# Feature Flags
REACT_APP_ENABLE_BOOKING=true
REACT_APP_ENABLE_PAYMENTS=false
REACT_APP_ENABLE_ANALYTICS=true
```

---

## 🤝 Contributing

1. **Fork the repository**
2. **Create a feature branch:**
   ```powershell
   git checkout -b feature/amazing-feature
   ```
3. **Commit your changes:**
   ```powershell
   git commit -m "Add amazing feature"
   ```
4. **Push to the branch:**
   ```powershell
   git push origin feature/amazing-feature
   ```
5. **Open a Pull Request**

---

## 📄 License

This project is proprietary and confidential. All rights reserved to Sydney Adventures.

---

## 📞 Support

For technical support or questions:

- **Email:** dev@sydneyadventures.com.au
- **Phone:** 0408 660 395
- **GitHub Issues:** [Create an issue](https://github.com/[your-username]/sydney-adventures-app/issues)

---

## 🔗 Links

- **Live Website:** https://sydneyadventures.com.au
- **Staging:** https://staging.sydneyadventures.com.au
- **Design System:** [Design Documentation](./docs/DESIGN_SYSTEM.md)
- **API Docs:** [API Documentation](./docs/API_DOCUMENTATION.md)

---

## 📈 Project Status

- **Version:** 1.0.0
- **Status:** In Development
- **Last Updated:** September 2025
- **Next Release:** Q4 2025

---

*Built with ❤️ for Sydney Adventures - Making every journey an adventure!*
