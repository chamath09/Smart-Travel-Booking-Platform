# Smart Travel Booking Platform

## ITS 4243 - Microservices and Cloud Computing - Assignment 02
**University of Sri Jayewardenepura**  
**Faculty of Technology**  
**Department of Information Communication Technology**

---

## 📋 Table of Contents
1. [Project Overview](#project-overview)
2. [System Architecture](#system-architecture)
3. [Microservices Details](#microservices-details)
4. [Technology Stack](#technology-stack)
5. [Folder Structure](#folder-structure)
6. [Communication Patterns](#communication-patterns)
7. [Installation & Setup](#installation--setup)
8. [Running the Application](#running-the-application)
9. [Testing Guide](#testing-guide)
10. [API Documentation](#api-documentation)
11. [Postman Collection](#postman-collection)
12. [Troubleshooting](#troubleshooting)

---

## 🎯 Project Overview

Smart Travel Booking Platform is a distributed microservices-based travel booking system that demonstrates inter-service communication using modern Spring Boot technologies including **Feign Client**, **WebClient**, and **REST APIs**.

### Assignment Requirements ✅
- ✅ 6 Microservices implemented
- ✅ No deprecated technologies (No RestTemplate)
- ✅ Feign Client for Flight and Hotel services
- ✅ WebClient for User, Notification, and Payment services
- ✅ Spring Boot 3.2.0 with Java 21
- ✅ Swagger/OpenAPI documentation
- ✅ PostgreSQL database per service
- ✅ Exception handling and proper response models
- ✅ Each service on separate port

---

## 🏗️ System Architecture

### Architecture Diagram

```
                         ┌─────────────────┐
                         │   User Service  │
                         │   Port: 8081    │
                         └────────┬────────┘
                                  │
                                  │ WebClient
                                  │
         ┌────────────────────────┼────────────────────────┐
         │                        │                        │
         │                        ▼                        │
    ┌────┴─────┐         ┌───────────────┐         ┌─────┴──────┐
    │  Flight  │◄────────│   BOOKING     │────────►│   Hotel    │
    │  Service │  Feign  │   SERVICE     │  Feign  │  Service   │
    │  :8082   │         │   :8084       │         │   :8083    │
    └──────────┘         │ (Orchestrator)│         └────────────┘
                         └───────┬───────┘
                                 │
                                 │ WebClient
                                 │
                    ┌────────────┼────────────┐
                    │            │            │
                    ▼            ▼            ▼
            ┌──────────┐  ┌────────────┐  ┌──────────────┐
            │ Payment  │  │Notification│  │   Database   │
            │ Service  │  │  Service   │  │  PostgreSQL  │
            │  :8085   │  │   :8086    │  │              │
            └──────────┘  └────────────┘  └──────────────┘
                 │                │
                 │ WebClient      │
                 │                │
                 └────────────────┘
```

### Communication Flow

```
1. User Request → Booking Service
2. Booking Service → User Service (WebClient - Validate User)
3. Booking Service → Flight Service (Feign Client - Check Availability)
4. Booking Service → Hotel Service (Feign Client - Check Availability)
5. Booking Service → Payment Service (WebClient - Process Payment)
6. Booking Service → Notification Service (WebClient - Send Confirmation)
7. Response → User
```

---

## 🔧 Microservices Details

### 1. User Service (Port 8081)
**Purpose:** Manages user accounts, authentication, and profiles

**Database:** `user_service_db`

**Key Features:**
- User registration and management
- User validation for bookings
- Profile management

**Endpoints:**
- `POST /api/users` - Create user
- `GET /api/users/{id}` - Get user by ID
- `GET /api/users/email/{email}` - Get user by email
- `PUT /api/users/{id}` - Update user
- `DELETE /api/users/{id}` - Soft delete user
- `GET /api/users/{id}/validate` - Validate user for booking

---

### 2. Flight Service (Port 8082)
**Purpose:** Manages flight information and seat availability

**Database:** `flight_service_db`

**Key Features:**
- Flight CRUD operations
- Seat availability checking
- Flight search by route and date
- Seat booking and release

**Endpoints:**
- `POST /api/flights` - Create flight
- `GET /api/flights/{id}` - Get flight details
- `GET /api/flights/search` - Search flights
- `GET /api/flights/{id}/availability` - Check seat availability
- `POST /api/flights/{id}/book` - Book seats
- `POST /api/flights/{id}/release` - Release seats

**Communication:** Called by Booking Service via **Feign Client**

---

### 3. Hotel Service (Port 8083)
**Purpose:** Manages hotel information and room availability

**Database:** `hotel_service_db`

**Key Features:**
- Hotel CRUD operations
- Room availability management
- Hotel search by city and criteria
- Room booking and release

**Endpoints:**
- `POST /api/hotels` - Create hotel
- `GET /api/hotels/{id}` - Get hotel details
- `GET /api/hotels/search` - Search hotels
- `GET /api/hotels/{id}/availability` - Check room availability
- `POST /api/hotels/{id}/book` - Book rooms
- `POST /api/hotels/{id}/release` - Release rooms

**Communication:** Called by Booking Service via **Feign Client**

---

### 4. Booking Service (Port 8084) ⭐ **Main Orchestrator**
**Purpose:** Orchestrates the entire booking workflow

**Database:** `booking_service_db`

**Key Features:**
- Coordinates all booking operations
- Integrates with all other services
- Manages booking lifecycle
- Calculates total costs
- Handles booking confirmation/cancellation

**Endpoints:**
- `POST /api/bookings` - Create booking
- `GET /api/bookings/{id}` - Get booking details
- `GET /api/bookings/reference/{reference}` - Get by reference
- `GET /api/bookings/user/{userId}` - Get user bookings
- `POST /api/bookings/{id}/confirm` - Confirm booking
- `DELETE /api/bookings/{id}` - Cancel booking

**Communication:**
- **Feign Client:** Flight Service, Hotel Service
- **WebClient:** User Service, Notification Service
- **Receives calls from:** Payment Service (WebClient)

---

### 5. Payment Service (Port 8085)
**Purpose:** Handles payment processing and transactions

**Database:** `payment_service_db`

**Key Features:**
- Payment processing
- Transaction management
- Refund processing
- Payment status tracking

**Endpoints:**
- `POST /api/payments` - Process payment
- `GET /api/payments/{id}` - Get payment details
- `GET /api/payments/booking/{bookingId}` - Get booking payments
- `POST /api/payments/{id}/refund` - Process refund

**Communication:** Calls Booking Service via **WebClient**

---

### 6. Notification Service (Port 8086)
**Purpose:** Sends notifications to users

**Database:** `notification_service_db`

**Key Features:**
- Email notifications
- SMS notifications (placeholder)
- Booking confirmations
- Payment receipts

**Endpoints:**
- `POST /api/notifications` - Send notification
- `POST /api/notifications/bulk` - Send bulk notifications
- `GET /api/notifications/user/{userId}` - Get user notifications
- `GET /api/notifications/{id}` - Get notification details

**Communication:** Called by Booking Service via **WebClient**

---

## 💻 Technology Stack

### Backend Framework
- **Spring Boot:** 3.2.0
- **Java:** 21 (LTS)
- **Spring Data JPA:** Data persistence
- **Spring Web:** RESTful services
- **Spring Cloud OpenFeign:** Declarative REST clients
- **Spring WebFlux:** Reactive HTTP client (WebClient)

### Database
- **PostgreSQL:** 12+
- **Hibernate:** ORM framework

### Communication
- **Feign Client:** Flight & Hotel service communication
- **WebClient:** User, Notification, Payment communication
- **REST API:** Standard HTTP endpoints

### API Documentation
- **SpringDoc OpenAPI:** 2.3.0
- **Swagger UI:** Interactive API documentation

### Monitoring
- **Spring Boot Actuator:** Health checks and metrics
- **Micrometer:** Application metrics

### Build Tool
- **Maven:** 3.6+
- **Maven Wrapper:** Included in each service

---

## 📁 Folder Structure

```
Smart Travel Booking Platform/
│
├── User-Service/
│   ├── src/
│   │   ├── main/
│   │   │   ├── java/com/Smart/Travel/Booking/Platform/User/Service/
│   │   │   │   ├── controller/
│   │   │   │   │   └── UserController.java
│   │   │   │   ├── service/
│   │   │   │   │   └── UserService.java
│   │   │   │   ├── repository/
│   │   │   │   │   └── UserRepository.java
│   │   │   │   ├── entity/
│   │   │   │   │   └── User.java
│   │   │   │   ├── dto/
│   │   │   │   │   ├── UserDTO.java
│   │   │   │   │   ├── CreateUserRequest.java
│   │   │   │   │   └── UpdateUserRequest.java
│   │   │   │   ├── exception/
│   │   │   │   │   ├── ResourceNotFoundException.java
│   │   │   │   │   └── GlobalExceptionHandler.java
│   │   │   │   ├── config/
│   │   │   │   │   └── OpenApiConfig.java
│   │   │   │   └── UserServiceApplication.java
│   │   │   └── resources/
│   │   │       └── application.yml
│   │   └── test/
│   ├── pom.xml
│   └── mvnw, mvnw.cmd
│
├── Flight-Service/
│   ├── src/
│   │   ├── main/
│   │   │   ├── java/com/Smart/Travel/Booking/Platform/Flight/Service/
│   │   │   │   ├── controller/
│   │   │   │   ├── service/
│   │   │   │   ├── repository/
│   │   │   │   ├── entity/
│   │   │   │   ├── dto/
│   │   │   │   ├── exception/
│   │   │   │   ├── config/
│   │   │   │   └── FlightServiceApplication.java
│   │   │   └── resources/
│   │   │       └── application.yml
│   │   └── test/
│   └── pom.xml
│
├── Hotel-Service/
│   ├── src/
│   │   ├── main/
│   │   │   ├── java/com/Smart/Travel/Booking/Platform/Hotel/Service/
│   │   │   │   ├── controller/
│   │   │   │   ├── service/
│   │   │   │   ├── repository/
│   │   │   │   ├── entity/
│   │   │   │   ├── dto/
│   │   │   │   ├── exception/
│   │   │   │   ├── config/
│   │   │   │   └── HotelServiceApplication.java
│   │   │   └── resources/
│   │   │       └── application.yml
│   │   └── test/
│   └── pom.xml
│
├── Booking-Service/ ⭐ (Main Orchestrator)
│   ├── src/
│   │   ├── main/
│   │   │   ├── java/com/Smart/Travel/Booking/Platform/Booking/Service/
│   │   │   │   ├── controller/
│   │   │   │   │   └── BookingController.java
│   │   │   │   ├── service/
│   │   │   │   │   ├── BookingService.java
│   │   │   │   │   ├── UserServiceClient.java (WebClient)
│   │   │   │   │   └── NotificationServiceClient.java (WebClient)
│   │   │   │   ├── client/
│   │   │   │   │   ├── FlightServiceClient.java (Feign)
│   │   │   │   │   └── HotelServiceClient.java (Feign)
│   │   │   │   ├── repository/
│   │   │   │   ├── entity/
│   │   │   │   ├── dto/
│   │   │   │   ├── exception/
│   │   │   │   ├── config/
│   │   │   │   │   ├── WebClientConfig.java
│   │   │   │   │   └── OpenApiConfig.java
│   │   │   │   └── BookingServiceApplication.java (@EnableFeignClients)
│   │   │   └── resources/
│   │   │       └── application.yml
│   │   └── test/
│   └── pom.xml
│
├── Payment-Service/
│   ├── src/
│   │   ├── main/
│   │   │   ├── java/com/Smart/Travel/Booking/Platform/Payment/Service/
│   │   │   │   ├── controller/
│   │   │   │   ├── service/
│   │   │   │   │   └── BookingServiceClient.java (WebClient)
│   │   │   │   ├── repository/
│   │   │   │   ├── entity/
│   │   │   │   ├── dto/
│   │   │   │   ├── exception/
│   │   │   │   ├── config/
│   │   │   │   └── PaymentServiceApplication.java
│   │   │   └── resources/
│   │   │       └── application.yml
│   │   └── test/
│   └── pom.xml
│
├── Notification-Service/
│   ├── src/
│   │   ├── main/
│   │   │   ├── java/com/Smart/Travel/Booking/Platform/Notification/Service/
│   │   │   │   ├── controller/
│   │   │   │   ├── service/
│   │   │   │   ├── repository/
│   │   │   │   ├── entity/
│   │   │   │   ├── dto/
│   │   │   │   ├── exception/
│   │   │   │   ├── config/
│   │   │   │   └── NotificationServiceApplication.java
│   │   │   └── resources/
│   │   │       └── application.yml
│   │   └── test/
│   └── pom.xml
│
├── database_setup.sql
├── README.md (this file)
├── QUICK_START.md
├── CONFIGURATION_SUMMARY.md
├── BOOKING_SERVICE_FIX.md
├── TESTING_GUIDE.md
└── Postman Collection/
    └── Smart-Travel-Booking-Platform.postman_collection.json
```

---

## 🔄 Communication Patterns

### 1. Feign Client Communication
**Used in:** Booking Service → Flight Service, Hotel Service

**Configuration:**
```java
@FeignClient(name = "flight-service", url = "${services.flight.url}")
public interface FlightServiceClient {
    @GetMapping("/api/flights/{id}")
    FlightDTO getFlightById(@PathVariable("id") Long id);
    
    @PostMapping("/api/flights/{id}/book")
    FlightDTO bookSeats(@PathVariable("id") Long id, 
                        @RequestParam("numberOfSeats") Integer numberOfSeats);
}
```

**Activation:**
```java
@SpringBootApplication
@EnableFeignClients
public class BookingServiceApplication {
    // ...
}
```

### 2. WebClient Communication
**Used in:** 
- Booking Service → User Service
- Booking Service → Notification Service
- Payment Service → Booking Service

**Configuration:**
```java
@Configuration
public class WebClientConfig {
    @Bean
    public WebClient.Builder webClientBuilder() {
        return WebClient.builder();
    }
}
```

**Usage Example:**
```java
@Service
public class UserServiceClient {
    private final WebClient.Builder webClientBuilder;
    
    @Value("${services.user.url}")
    private String userServiceUrl;
    
    public Mono<UserDTO> getUserById(Long userId) {
        return webClientBuilder.build()
            .get()
            .uri(userServiceUrl + "/api/users/{id}", userId)
            .retrieve()
            .bodyToMono(UserDTO.class);
    }
}
```

### 3. REST API Controllers
**All services expose standard REST endpoints**

```java
@RestController
@RequestMapping("/api/users")
public class UserController {
    @PostMapping
    public ResponseEntity<UserDTO> createUser(@Valid @RequestBody CreateUserRequest request) {
        // Implementation
    }
}
```

---

## 🚀 Installation & Setup

### Prerequisites
- **Java 21 or higher** (JDK installed)
- **PostgreSQL 12 or higher** (Running on port 5432)
- **Maven 3.6+** (or use included Maven wrapper)
- **Git** (for cloning repository)
- **Postman** (for API testing)
- **Web Browser** (for Swagger UI)

### Step 1: Clone Repository
```bash
git clone <repository-url>
cd "Smart Travel Booking Platform"
```

### Step 2: Setup PostgreSQL Databases

#### Option 1: Using SQL Script
```bash
psql -U postgres -f database_setup.sql
```

#### Option 2: Manual Creation
Open pgAdmin or psql and run:
```sql
CREATE DATABASE user_service_db;
CREATE DATABASE flight_service_db;
CREATE DATABASE hotel_service_db;
CREATE DATABASE booking_service_db;
CREATE DATABASE payment_service_db;
CREATE DATABASE notification_service_db;
```

### Step 3: Configure Database Credentials
All services are configured with:
- **Username:** `postgres`
- **Password:** `1234`
- **Host:** `localhost`
- **Port:** `5432`

If your PostgreSQL uses different credentials, update `application.yml` in each service.

### Step 4: Build All Services

#### Windows:
```cmd
cd User-Service
mvnw.cmd clean install
cd ..

cd Flight-Service
mvnw.cmd clean install
cd ..

cd Hotel-Service
mvnw.cmd clean install
cd ..

cd Booking-Service
mvnw.cmd clean install
cd ..

cd Payment-Service
mvnw.cmd clean install
cd ..

cd Notification-Service
mvnw.cmd clean install
cd ..
```

#### Linux/Mac:
```bash
cd User-Service && ./mvnw clean install && cd ..
cd Flight-Service && ./mvnw clean install && cd ..
cd Hotel-Service && ./mvnw clean install && cd ..
cd Booking-Service && ./mvnw clean install && cd ..
cd Payment-Service && ./mvnw clean install && cd ..
cd Notification-Service && ./mvnw clean install && cd ..
```

---

## ▶️ Running the Application

### Service Ports
| Service | Port | Database |
|---------|------|----------|
| User Service | 8081 | user_service_db |
| Flight Service | 8082 | flight_service_db |
| Hotel Service | 8083 | hotel_service_db |
| Booking Service | 8084 | booking_service_db |
| Payment Service | 8085 | payment_service_db |
| Notification Service | 8086 | notification_service_db |

### ⚠️ Important: Start Order

Services must be started in this specific order:

1. **User Service** (8081) - Required by Booking Service
2. **Flight Service** (8082) - Required by Booking Service
3. **Hotel Service** (8083) - Required by Booking Service
4. **Payment Service** (8085) - Called by Booking Service
5. **Notification Service** (8086) - Called by Booking Service
6. **Booking Service** (8084) - Main Orchestrator (start last)

### Starting Services

Open **6 separate terminal windows** (one for each service):

#### Terminal 1 - User Service:
```cmd
cd User-Service
mvnw.cmd spring-boot:run
```
Wait for: `Started UserServiceApplication`

#### Terminal 2 - Flight Service:
```cmd
cd Flight-Service
mvnw.cmd spring-boot:run
```
Wait for: `Started FlightServiceApplication`

#### Terminal 3 - Hotel Service:
```cmd
cd Hotel-Service
mvnw.cmd spring-boot:run
```
Wait for: `Started HotelServiceApplication`

#### Terminal 4 - Payment Service:
```cmd
cd Payment-Service
mvnw.cmd spring-boot:run
```
Wait for: `Started PaymentServiceApplication`

#### Terminal 5 - Notification Service:
```cmd
cd Notification-Service
mvnw.cmd spring-boot:run
```
Wait for: `Started NotificationServiceApplication`

#### Terminal 6 - Booking Service:
```cmd
cd Booking-Service
mvnw.cmd spring-boot:run
```
Wait for: `Started BookingServiceApplication`

### Verify All Services Are Running

Check health endpoints:
```bash
curl http://localhost:8081/actuator/health
curl http://localhost:8082/actuator/health
curl http://localhost:8083/actuator/health
curl http://localhost:8084/actuator/health
curl http://localhost:8085/actuator/health
curl http://localhost:8086/actuator/health
```

All should return: `{"status":"UP"}`

---

## 🧪 Testing Guide

### Testing Methods
1. **Swagger UI** - Interactive browser-based testing
2. **Postman** - Comprehensive API testing
3. **cURL** - Command-line testing

---

## 📚 Complete Testing Workflow for Assignment

### Phase 1: Setup Test Data

#### 1.1 Create a User
**Service:** User Service (8081)  
**Method:** POST  
**Endpoint:** `http://localhost:8081/api/users`

**Swagger UI:**
1. Open http://localhost:8081/swagger-ui.html
2. Expand `POST /api/users`
3. Click "Try it out"
4. Use this JSON:
```json
{
  "username": "john_doe",
  "email": "john.doe@example.com",
  "password": "Password123!",
  "firstName": "John",
  "lastName": "Doe",
  "phoneNumber": "+94771234567"
}
```
5. Click "Execute"
6. **Save the returned `id`** (e.g., 1)

**Expected Response:** 201 Created
```json
{
  "id": 1,
  "username": "john_doe",
  "email": "john.doe@example.com",
  "firstName": "John",
  "lastName": "Doe",
  "isActive": true
}
```

#### 1.2 Create Flights
**Service:** Flight Service (8082)  
**Endpoint:** `http://localhost:8082/api/flights`

**Flight 1:**
```json
{
  "flightNumber": "UL455",
  "airline": "SriLankan Airlines",
  "origin": "Colombo (CMB)",
  "destination": "Dubai (DXB)",
  "departureTime": "2025-12-15T10:00:00",
  "arrivalTime": "2025-12-15T13:30:00",
  "price": 45000.00,
  "totalSeats": 180,
  "availableSeats": 180,
  "status": "SCHEDULED"
}
```
**Save `flightId`** (e.g., 1)

**Flight 2:**
```json
{
  "flightNumber": "QR651",
  "airline": "Qatar Airways",
  "origin": "Colombo (CMB)",
  "destination": "Doha (DOH)",
  "departureTime": "2025-12-16T14:00:00",
  "arrivalTime": "2025-12-16T17:45:00",
  "price": 55000.00,
  "totalSeats": 200,
  "availableSeats": 200,
  "status": "SCHEDULED"
}
```
**Save `flightId`** (e.g., 2)

#### 1.3 Create Hotels
**Service:** Hotel Service (8083)  
**Endpoint:** `http://localhost:8083/api/hotels`

**Hotel 1:**
```json
{
  "name": "Cinnamon Grand Colombo",
  "address": "77 Galle Road, Colombo 03",
  "city": "Colombo",
  "country": "Sri Lanka",
  "rating": 5.0,
  "description": "Luxury 5-star hotel in heart of Colombo",
  "amenities": "WiFi, Pool, Spa, Gym, Restaurant",
  "pricePerNight": 15000.00,
  "totalRooms": 100,
  "availableRooms": 100,
  "isActive": true
}
```
**Save `hotelId`** (e.g., 1)

**Hotel 2:**
```json
{
  "name": "Shangri-La Hotel",
  "address": "1 Galle Face, Colombo 02",
  "city": "Colombo",
  "country": "Sri Lanka",
  "rating": 5.0,
  "description": "Beachfront luxury hotel",
  "amenities": "WiFi, Beach Access, Pool, Spa, Fine Dining",
  "pricePerNight": 20000.00,
  "totalRooms": 80,
  "availableRooms": 80,
  "isActive": true
}
```
**Save `hotelId`** (e.g., 2)

---

### Phase 2: Test Individual Services

#### 2.1 Test User Service
**Endpoint:** GET `http://localhost:8081/api/users/1`

Verify you can retrieve the user created in step 1.1

#### 2.2 Test Flight Service - Search Flights
**Endpoint:** GET `http://localhost:8082/api/flights/search`

**Parameters:**
- origin: `Colombo (CMB)`
- destination: `Dubai (DXB)`
- startDate: `2025-12-15T00:00:00`
- endDate: `2025-12-16T23:59:59`
- requiredSeats: `2`

Should return available flights.

#### 2.3 Test Hotel Service - Search Hotels
**Endpoint:** GET `http://localhost:8083/api/hotels/search`

**Parameters:**
- city: `Colombo`
- maxPrice: `25000`
- requiredRooms: `1`

Should return available hotels.

---

### Phase 3: Test Complete Booking Flow 🎯

This demonstrates the **main orchestration** required for the assignment.

#### 3.1 Create Complete Booking
**Service:** Booking Service (8084)  
**Method:** POST  
**Endpoint:** `http://localhost:8084/api/bookings`

**Request Body:**
```json
{
  "userId": 1,
  "flightId": 1,
  "hotelId": 1,
  "numberOfPassengers": 2,
  "numberOfRooms": 1,
  "checkInDate": "2025-12-15",
  "checkOutDate": "2025-12-19",
  "specialRequests": "Late check-in requested"
}
```

**What Happens Behind the Scenes:**
1. ✅ **Booking Service → User Service** (WebClient)
   - Validates user exists and is active
   
2. ✅ **Booking Service → Flight Service** (Feign Client)
   - Checks flight availability
   - Books seats (reduces availableSeats)
   
3. ✅ **Booking Service → Hotel Service** (Feign Client)
   - Checks hotel room availability
   - Books rooms (reduces availableRooms)
   
4. ✅ **Booking Service** (Internal)
   - Calculates total cost (flight + hotel)
   - Creates booking with status PENDING
   - Generates booking reference (e.g., BK-1234567890)
   
5. ✅ **Booking Service → Payment Service** (WebClient)
   - Initiates payment processing
   
6. ✅ **Booking Service → Notification Service** (WebClient)
   - Sends booking confirmation email
   
7. ✅ **Booking Service** (Internal)
   - Updates booking status to CONFIRMED
   - Returns complete booking details

**Expected Response:** 201 Created
```json
{
  "id": 1,
  "bookingReference": "BK-1701338400123",
  "userId": 1,
  "userName": "John Doe",
  "userEmail": "john.doe@example.com",
  "flightId": 1,
  "flightNumber": "UL455",
  "flightRoute": "Colombo (CMB) → Dubai (DXB)",
  "hotelId": 1,
  "hotelName": "Cinnamon Grand Colombo",
  "numberOfPassengers": 2,
  "numberOfRooms": 1,
  "checkInDate": "2025-12-15",
  "checkOutDate": "2025-12-19",
  "flightCost": 90000.00,
  "hotelCost": 60000.00,
  "totalAmount": 150000.00,
  "status": "CONFIRMED",
  "bookingDate": "2025-11-30T14:30:00",
  "specialRequests": "Late check-in requested"
}
```

**Save the `bookingId` and `bookingReference`**

---

### Phase 4: Verify Communication Flow

#### 4.1 Verify User Was Validated
**Check User Service logs** - Should show:
```
INFO: Fetching user with id: 1
INFO: User validated successfully
```

#### 4.2 Verify Flight Booking (Feign Client)
**Endpoint:** GET `http://localhost:8082/api/flights/1`

Verify `availableSeats` decreased by 2 (from 180 to 178)

#### 4.3 Verify Hotel Booking (Feign Client)
**Endpoint:** GET `http://localhost:8083/api/hotels/1`

Verify `availableRooms` decreased by 1 (from 100 to 99)

#### 4.4 Verify Notification Sent (WebClient)
**Endpoint:** GET `http://localhost:8086/api/notifications/user/1`

Should show booking confirmation notification sent to user.

---

### Phase 5: Test Payment Processing

#### 5.1 Process Payment
**Service:** Payment Service (8085)  
**Method:** POST  
**Endpoint:** `http://localhost:8085/api/payments`

**Request:**
```json
{
  "bookingId": 1,
  "userId": 1,
  "amount": 150000.00,
  "paymentMethod": "CREDIT_CARD",
  "cardNumber": "4111111111111111",
  "cardHolderName": "John Doe",
  "expiryMonth": "12",
  "expiryYear": "2026",
  "cvv": "123"
}
```

**What Happens:**
1. ✅ **Payment Service → Booking Service** (WebClient)
   - Fetches booking details
   - Validates booking exists and amount matches
   
2. ✅ **Payment Service** (Internal)
   - Processes payment
   - Creates transaction record
   - Generates transaction ID
   
3. ✅ **Payment Service → Booking Service** (WebClient)
   - Updates booking payment status

**Expected Response:** 201 Created
```json
{
  "id": 1,
  "transactionId": "TXN-1701338500456",
  "bookingId": 1,
  "userId": 1,
  "amount": 150000.00,
  "paymentMethod": "CREDIT_CARD",
  "status": "COMPLETED",
  "paymentDate": "2025-11-30T14:35:00"
}
```

---

### Phase 6: Additional Test Cases

#### 6.1 Test Booking Retrieval
**Endpoint:** GET `http://localhost:8084/api/bookings/1`

Verify you can retrieve complete booking details.

#### 6.2 Test User's All Bookings
**Endpoint:** GET `http://localhost:8084/api/bookings/user/1`

Should return all bookings for user ID 1.

#### 6.3 Test Booking by Reference
**Endpoint:** GET `http://localhost:8084/api/bookings/reference/BK-1701338400123`

Should return booking details by reference number.

#### 6.4 Test Booking Cancellation
**Endpoint:** DELETE `http://localhost:8084/api/bookings/1`

Should cancel booking and return:
- Released flight seats
- Released hotel rooms
- Updated booking status to CANCELLED

---

## 📖 API Documentation (Swagger UI)

Access interactive API documentation for each service:

| Service | Swagger UI URL |
|---------|---------------|
| User Service | http://localhost:8081/swagger-ui.html |
| Flight Service | http://localhost:8082/swagger-ui.html |
| Hotel Service | http://localhost:8083/swagger-ui.html |
| Booking Service | http://localhost:8084/swagger-ui.html |
| Payment Service | http://localhost:8085/swagger-ui.html |
| Notification Service | http://localhost:8086/swagger-ui.html |

### Using Swagger UI
1. Open the Swagger URL for any service
2. Browse available endpoints organized by controllers
3. Click on any endpoint to expand it
4. Click **"Try it out"** button
5. Fill in request parameters/body
6. Click **"Execute"**
7. View response with status code and body

---

## 📮 Postman Collection

### Import Postman Collection

1. Open Postman
2. Click **Import**
3. Select file: `Smart-Travel-Booking-Platform.postman_collection.json`
4. Collection will be imported with all endpoints

### Postman Collection Structure
```
Smart Travel Booking Platform
├── 1. User Service
│   ├── Create User
│   ├── Get User by ID
│   ├── Get All Users
│   ├── Update User
│   └── Delete User
├── 2. Flight Service
│   ├── Create Flight
│   ├── Get Flight by ID
│   ├── Search Flights
│   ├── Check Availability
│   └── Book Seats
├── 3. Hotel Service
│   ├── Create Hotel
│   ├── Get Hotel by ID
│   ├── Search Hotels
│   ├── Check Availability
│   └── Book Rooms
├── 4. Booking Service (Main Flow)
│   ├── Create Complete Booking ⭐
│   ├── Get Booking by ID
│   ├── Get Booking by Reference
│   ├── Get User Bookings
│   ├── Confirm Booking
│   └── Cancel Booking
├── 5. Payment Service
│   ├── Process Payment
│   ├── Get Payment by ID
│   ├── Get Booking Payments
│   └── Process Refund
└── 6. Notification Service
    ├── Send Notification
    ├── Get User Notifications
    └── Get Notification by ID
```

### Environment Variables
Create a Postman environment with:
```
BASE_URL_USER: http://localhost:8081
BASE_URL_FLIGHT: http://localhost:8082
BASE_URL_HOTEL: http://localhost:8083
BASE_URL_BOOKING: http://localhost:8084
BASE_URL_PAYMENT: http://localhost:8085
BASE_URL_NOTIFICATION: http://localhost:8086
```

---

## 🔍 Assignment Testing Checklist

### Communication Requirements ✅

- [ ] **REST API Controllers** - All services have standard REST endpoints
- [ ] **No RestTemplate** - Only WebClient and Feign used
- [ ] **Feign Client** for:
  - [ ] Booking → Flight (FlightServiceClient.java)
  - [ ] Booking → Hotel (HotelServiceClient.java)
- [ ] **WebClient** for:
  - [ ] Booking → User (UserServiceClient.java)
  - [ ] Booking → Notification (NotificationServiceClient.java)
  - [ ] Payment → Booking (BookingServiceClient.java)

### Functional Requirements ✅

- [ ] User creation and validation works
- [ ] Flight CRUD and booking works
- [ ] Hotel CRUD and booking works
- [ ] Complete booking flow works end-to-end
- [ ] Payment processing works
- [ ] Notifications are sent
- [ ] Each service on separate port (8081-8086)
- [ ] Exception handling implemented
- [ ] Proper DTOs and response models

### Documentation Requirements ✅

- [ ] README with architecture diagram
- [ ] Swagger documentation available
- [ ] Postman collection provided
- [ ] Testing guide included
- [ ] Screenshots of successful interactions

## 🐛 Troubleshooting

### Service Won't Start

**Error:** Port already in use
```
Port 8081 is already in use
```
**Solution:** Kill the process or change port in application.yml

**Error:** Database connection failed
```
Connection to localhost:5432 refused
```
**Solution:**
- Check PostgreSQL is running
- Verify database exists
- Check credentials (postgres/1234)

### Feign Client Error

**Error:** Bean of type FlightServiceClient not found
```
Solution: Ensure @EnableFeignClients annotation is present in BookingServiceApplication.java
```

**Error:** Connection refused
```
Solution: Ensure target service (Flight/Hotel) is running before starting Booking Service
```

### WebClient Error

**Error:** Connection refused
```
Solution: Ensure target service is running and URL in application.yml is correct
```

### Database Error

**Error:** Table doesn't exist
```
Solution: Set spring.jpa.hibernate.ddl-auto=update in application.yml
```

---

## 📦 Submission Package

### Create Submission Folder Structure:
```
ITS4243_Assignment02_<YourID>/
├── Source Code/
│   ├── User-Service/
│   ├── Flight-Service/
│   ├── Hotel-Service/
│   ├── Booking-Service/
│   ├── Payment-Service/
│   └── Notification-Service/
├── Documentation/
│   ├── README.md
│   ├── Architecture_Diagram.png
│   ├── Communication_Flow.pdf
│   └── Database_Schema.pdf
├── Testing/
│   ├── Postman_Collection.json
│   ├── Test_Results.pdf
│   └── Screenshots/
│       ├── 01_All_Services_Running.png
│       ├── 02_Swagger_UI_User.png
│       ├── 03_Swagger_UI_Flight.png
│       ├── 04_Swagger_UI_Hotel.png
│       ├── 05_Swagger_UI_Booking.png
│       ├── 06_Swagger_UI_Payment.png
│       ├── 07_Swagger_UI_Notification.png
│       ├── 08_Create_User.png
│       ├── 09_Create_Flight.png
│       ├── 10_Create_Hotel.png
│       ├── 11_Complete_Booking_Flow.png ⭐
│       ├── 12_Payment_Processing.png
│       ├── 13_Notification_Sent.png
│       ├── 14_Database_View.png
│       └── 15_Postman_Tests.png
└── GitHub_Link.txt
```
## 📧 Support & Contact

For issues or questions:
- Check TROUBLESHOOTING section
- Review service logs in terminal
- Verify all services are running
- Check database connections

---

## ✅ Final Checklist Before Submission

### Code Quality
- [ ] All services compile without errors
- [ ] No deprecated technologies used (No RestTemplate)
- [ ] Proper exception handling implemented
- [ ] DTOs and entities properly defined
- [ ] Services follow REST best practices

### Communication
- [ ] @EnableFeignClients annotation in BookingServiceApplication
- [ ] Feign clients for Flight and Hotel services
- [ ] WebClient for User, Notification, Payment services
- [ ] All service URLs configured in application.yml

### Testing
- [ ] All 6 services start successfully
- [ ] Health endpoints return UP status
- [ ] Swagger UI accessible for all services
- [ ] Complete booking flow works end-to-end
- [ ] Postman collection tested

### Documentation
- [ ] README.md complete and accurate
- [ ] Architecture diagram created
- [ ] Communication flow explained
- [ ] All screenshots captured
- [ ] GitHub repository created and shared

### Database
- [ ] All 6 databases created
- [ ] Tables auto-created by Hibernate
- [ ] Sample data can be inserted
- [ ] Credentials documented

---

## 📜 License

This project is submitted as part of ITS 4243 coursework at University of Sri Jayewardenepura.

---

## 🙏 Acknowledgments

- University of Sri Jayewardenepura
- Faculty of Technology
- Department of ICT
- ITS 4243 Course Instructors


**END OF README**

