# dbd281-fifa-2026-database-project
DBD281 group project: a SQL Server relational database for managing the 2026 FIFA World Cup tournament operations.

# FIFA 2026 Tournament Database System

## 📘 Project Overview
This project is a **group-based Database Development project** focused on the design and implementation of a **relational database system** for managing the **2026 FIFA World Cup**. The tournament is hosted across the **United States, Canada, and Mexico**, and the database is designed to support core tournament operations using **Microsoft SQL Server** and **T‑SQL**.

The project covers both **theoretical database design** and **practical SQL implementation**, with a strong emphasis on **normalisation, data integrity, and real‑world business logic**.

---

## 🎯 Project Objectives
The main objectives of this project were to:
- Design a fully normalised relational database (up to **Third Normal Form – 3NF**)
- Model real‑world tournament operations using **entities, relationships, and business rules**
- Implement the database using **T‑SQL** (no design tools or auto‑generated scripts)
- Demonstrate understanding of advanced SQL concepts such as **procedures, functions, views, transactions, and security**

---

## 🧠 Database Features
The database supports the management of:
- 🏆 Tournaments and stages (group stage to final)
- 🌍 Host countries, cities, and stadiums
- ⚽ National teams and players
- 📅 Matches and match scheduling
- 🎟️ Ticket inventory and pricing
- 👤 Fans, bookings, and ticket allocations

The design ensures:
- Referential integrity through **primary and foreign keys**
- Proper handling of **many‑to‑many relationships** using junction tables
- Realistic business behaviour such as **ticket availability**, **booking allocation**, and **transaction safety**

---

## 🗂️ Key Database Components

### ✅ Tables
- Tournament
- Host
- Stadium
- Team
- Player
- Match
- Ticket
- Fan
- Booking
- Booking_Ticket (junction table)

### ✅ Normalisation
- Demonstrated progression from **UNF → 1NF → 2NF → 3NF**
- Removal of repeating groups, partial dependencies, and transitive dependencies
- Derived attributes (such as Age) calculated using functions instead of being stored

### ✅ Stored Procedures
- Transactional procedures to handle complex operations such as **ticket bookings**
- Use of parameters, identity handling, and error control
- Ensures atomicity using **BEGIN TRANSACTION / COMMIT / ROLLBACK**

### ✅ User‑Defined Functions
- Scalar functions for:
  - Calculating fan age from date of birth
  - Categorising ticket prices into pricing tiers (Budget, Standard, Premium)
- Functions are reusable and independent of table access

### ✅ Views
- Read‑only reporting layers to simplify data access, including:
  - Match schedule overview
  - Ticket pricing and availability
  - Fan booking and spending summaries

### ✅ Advanced T‑SQL Concepts
- Joins, subqueries, CTEs, and CASE statements
- Transactions and error handling (`TRY...CATCH`, `THROW`)
- Data security considerations and structured code organisation

---

## 🛠️ Technologies Used
- **Microsoft SQL Server**
- **Transact‑SQL (T‑SQL)**
- **Git & GitHub** for version control and collaboration

---

## 👥 Team Collaboration
This project was completed as a **group assignment**, with all members contributing to:
- Database design and ERD development
- Normalisation and business rule definition
- SQL implementation and testing
- Documentation and final submission preparation

All group members are included as **GitHub collaborators**.

---

## 📄 Notes
- This project focuses **strictly on database development**
- No user interface or front‑end application is included
- All SQL scripts are **manually written** (no design‑tool generated code)

---

## ✅ Status
✅ Database design complete  
✅ SQL implementation complete  
✅ Ready for assessment and review  

---

## 📌 Disclaimer
This repository is intended for **educational purposes only** as part of a Database Development module project.
