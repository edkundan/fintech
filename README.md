# FinTrack: Setup Guide for Other Computers

This guide details how to copy, configure, and run **FinTrack** on another computer.

---

## Prerequisites

Ensure the following tools are installed on the target computer:

1. **Java Development Kit (JDK 11 or higher)**
   - Verify by running: `java -version`
2. **Apache Maven (3.6.0 or higher)**
   - Verify by running: `mvn -version`
3. **MySQL Database Server (8.0 or higher)**
   - Verify by running: `mysql --version`

---

## Setup & Running Instructions

### Step 1: Copy the Project Files
Copy the entire project folder to the other computer. Ensure you include the following directories and files:
- `pom.xml` (Maven configuration)
- `src/` (All Java backend code and JSP/CSS/JS frontend views)
- `schema.sql` (Database initialization script)

### Step 2: Initialize the MySQL Database
1. Make sure your MySQL service is running on the other computer.
2. Open your terminal or command prompt, navigate to the folder containing `schema.sql`, and run the script to create the database and tables:
   - **If your MySQL root user has NO password:**
     ```bash
     mysql -u root < schema.sql
     ```
   - **If your MySQL root user HAS a password:**
     ```bash
     mysql -u root -p < schema.sql
     ```
     *(Type your password when prompted and press Enter).*

### Step 3: Configure Database Credentials (If Needed)
If the MySQL server on the other computer uses a password (or a username other than `root`), you must update the credentials in the Java source code:
1. Open the file: `src/main/java/com/fintrack/util/DBConnection.java`
2. Locate the database credential variables (around line 9-11):
   ```java
   private static final String USER = "root";
   private static final String PASSWORD = "your_actual_mysql_password_here";
   ```
3. Update the `PASSWORD` variable with the correct password. Save the file.

### Step 4: Package and Launch the Server
The project uses the **Cargo Maven Plugin** to download and configure Tomcat 9 automatically, meaning you do not need to install Tomcat manually.
1. Open a terminal or command prompt on the other computer.
2. Navigate to the project root directory (the folder containing the `pom.xml` file).
3. Build the application package:
   ```bash
   mvn clean package
   ```
4. Start the embedded Tomcat 9 server:
   ```bash
   mvn cargo:run
   ```
5. Wait until the terminal output prints:
   ```
   [INFO] Tomcat 9.0.83 started on port [8080]
   [INFO] Press Ctrl-C to stop the container...
   ```

### Step 5: Access FinTrack
Open your web browser and go to:
```url
http://localhost:8080/fintrack/
```
You can now create an account, log in, manage your budget, and track your daily transactions!
To stop the server at any time, go to the terminal where the command is running and press `Ctrl + C`.
