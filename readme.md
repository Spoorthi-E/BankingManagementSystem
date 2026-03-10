# 🏦 Banking Management System

A comprehensive web-based banking application built with Java, JSP, Servlets, and MySQL. This system provides a complete banking experience for both customers and administrators with features like account management, transactions, analytics, and security monitoring.

![Java](https://img.shields.io/badge/Java-ED8B00?style=for-the-badge&logo=java&logoColor=white)
![MySQL](https://img.shields.io/badge/MySQL-005C84?style=for-the-badge&logo=mysql&logoColor=white)
![HTML5](https://img.shields.io/badge/HTML5-E34F26?style=for-the-badge&logo=html5&logoColor=white)
![CSS3](https://img.shields.io/badge/CSS3-1572B6?style=for-the-badge&logo=css3&logoColor=white)
![JavaScript](https://img.shields.io/badge/JavaScript-F7DF1E?style=for-the-badge&logo=javascript&logoColor=black)

---

## ✨ Features

### 👤 Customer Portal

#### Account Management
- **User Registration & Login** - Secure authentication with password validation
- **Forgot Password & Reset** - Phone number verification and password reset functionality
- **Multiple Account Support** - Create and manage multiple SAVINGS and CURRENT accounts
- **Account Closure** - Close accounts with automatic final withdrawal processing

#### Banking Operations
- **Deposit Money** - Add funds to any active account (minimum ₹100)
- **Withdraw Money** - Withdraw cash with minimum balance protection (₹500)
- **Fund Transfer** - Transfer money between accounts with real-time balance updates
- **Quick Transfer** - Pre-filled transfers to saved beneficiaries

#### Transaction Management
- **Transaction History** - View all transactions with advanced filtering
  - Filter by account, transaction type, and date range
  - Search by description or reference number
  - Summary statistics (total deposits, withdrawals, net transfer)
- **PDF Statement Download** - Generate professional PDF statements with iText library
- **Recent Transactions Widget** - Dashboard widget showing last 5 transactions

#### Additional Features
- **Beneficiary Management** - Add, view, and delete beneficiaries for quick transfers
- **Analytics Dashboard** - Interactive charts powered by Chart.js
  - Income vs Expense trends
  - Income and Expense breakdowns
  - Monthly transaction volume
- **Profile Management** - Update personal information and change password
- **Toast Notifications** - Real-time success/error notifications
- **Session Timeout** - Automatic logout after 30 minutes of inactivity

---

### 🔐 Admin Portal

#### User Management
- **View All Users** - Complete user list with role and status badges
- **User Status Control** - Activate/Deactivate user accounts
- **Real-time Search** - Search users by name, username, email, or phone

#### Account Monitoring
- **View All Accounts** - System-wide account overview with owner details
- **Account Statistics** - Total accounts, active accounts, account types, total balance
- **Status Tracking** - Monitor active and closed accounts
- **Search Functionality** - Search by account number, owner, or type

#### Transaction Monitoring
- **View All Transactions** - Recent 50 transactions across the system
- **Transaction Analytics** - Total transactions, deposits, withdrawals
- **Search Capability** - Search by account number, owner, type, or description

#### Security & Analytics
- **Login Attempts Monitor** - Track successful and failed login attempts
  - IP address logging
  - Failure reason tracking (Invalid password, User not found)
  - Search by username or IP
- **System Reports** - 5 interactive Chart.js visualizations
  - User Growth Trend
  - User Status Breakdown
  - Account Type Distribution
  - Monthly Transaction Volume
  - System Balance Growth

---

## 🛠️ Technology Stack

### Backend
- **Java 17** - Core programming language
- **Java Servlets** - Request handling and business logic
- **JDBC** - Database connectivity
- **JSP** - Dynamic web pages

### Frontend
- **HTML5 & CSS3** - Structure and styling
- **JavaScript** - Interactive features
- **Chart.js** - Data visualization

### Database
- **MySQL 8.0** - Relational database management

### Libraries
- **iText 5.5.13.2** - PDF generation
- **MySQL Connector/J 9.5.0** - JDBC driver

### Server
- **Apache Tomcat 9.0** - Web application server
- **Eclipse IDE** - Development environment

---

## 📊 Database Schema

### Tables
- **users** - User authentication and profile information
- **accounts** - Bank account details
- **transactions** - All banking transactions
- **beneficiaries** - Saved beneficiaries for quick transfers
- **login_attempts** - Security audit log

### Key Features
- Foreign key constraints for data integrity
- Transaction-based operations for consistency
- Indexed columns for optimal query performance
- ENUM types for status and role management

---

## 🚀 Installation & Setup

### Prerequisites
- Java Development Kit (JDK) 17 or higher
- MySQL 8.0 or higher
- Apache Tomcat 9.0
- Eclipse IDE (or any Java IDE)

### Steps

1. **Clone or Download the Project**
```bash
   git clone https://github.com/Spoorthi-E/banking-management-system.git
```

2. **Setup MySQL Database**
   - Open MySQL Workbench
   - Run the `database.sql` file to create tables
   - Default admin credentials are created automatically

3. **Configure Database Connection**
   - Open `src/main/java/com/bank/util/DBConnection.java`
   - Update with your MySQL credentials:
```java
     private static final String PASSWORD = "your_mysql_password";
```

4. **Add Libraries to Project**
   - Libraries are in `WEB-INF/lib`:
     - `mysql-connector-j-9.5.0.jar`
     - `itextpdf-5.5.13.2.jar`

5. **Deploy to Tomcat**
   - Import project into Eclipse
   - Configure Tomcat 9.0 server
   - Run project on server

6. **Access the Application**
   - URL: `http://localhost:8080/BankingManagementSystem/`
   - **Admin Login:** `admin` / `admin123`
   - **Customer:** Register new account via registration page

---


## 📸 Screenshots

### Customer Portal

#### Login & Dashboard
![Login Page](screenshots/login.png)
*Secure login with username/password authentication*

![Dashboard](screenshots/dashboard.png)
*Customer dashboard with account overview and quick actions*

#### Banking Operations
![Transaction History](screenshots/transaction-history.png)
*Advanced transaction filtering and PDF export*

![Analytics 1](screenshots/analytics1.png)
![Analytics 2](screenshots/analytics2.png)
*Interactive charts showing spending patterns*

---

### Admin Portal

![Admin Dashboard](screenshots/admin-dashboard.png)
*System-wide statistics and monitoring*

![Login Attempts](screenshots/login-attempts.png)
*Security monitoring with login attempt tracking*

---

## 🎯 Key Highlights

### Security Features
- ✅ Session-based authentication
- ✅ Login attempt tracking with IP logging
- ✅ Automatic session timeout (30 minutes)
- ✅ Password validation and reset functionality
- ✅ Role-based access control (Admin/Customer)

### User Experience
- ✅ Responsive and intuitive UI
- ✅ Real-time toast notifications
- ✅ Interactive data visualization with Chart.js
- ✅ Professional PDF statement generation
- ✅ Advanced search and filtering

### Code Quality
- ✅ MVC architecture pattern
- ✅ Database transaction management
- ✅ Prepared statements (SQL injection prevention)
- ✅ Modular servlet-based design
- ✅ Clean separation of concerns

---

## 📝 Future Enhancements

- Email notifications for transactions
- Loan management system
- Fixed deposit accounts
- Cheque management
- Mobile responsive design
- Two-factor authentication
- Account statement scheduling
- Excel export functionality

---

## 👨‍💻 Developer

## 👨‍💻 Developer

**Spoorthi E**

BCA Student | Java Developer | Backend Enthusiast

📧 **Email:** spoorthirelekar@gmail.com  
💼 **LinkedIn:** [linkedin.com/in/spoorthi-e](https://www.linkedin.com/in/spoorthi-e)  
🐙 **GitHub:** [github.com/Spoorthi-E](https://github.com/Spoorthi-E)

---

## 📄 About This Project

A full-stack banking management system demonstrating enterprise Java development, featuring secure transaction processing, comprehensive analytics, PDF reporting, and administrative controls for user and account management.

### Technical Achievements
- Implemented ACID-compliant database transactions
- Designed RESTful servlet architecture
- Built secure session management system
- Integrated Chart.js for real-time data visualization
- Developed automated PDF generation using iText library

---

## 🙏 Acknowledgments

- **Chart.js** - For beautiful data visualizations
- **iText** - For PDF generation capabilities
- **Apache Tomcat** - For reliable web server
- **MySQL** - For robust database management

---

## 📞 Contact

For any queries or collaboration opportunities, feel free to reach out!

**📧 Email:** spoorthirelekar@gmail.com

---

*Built with ❤️ using Java, JSP, and MySQL*