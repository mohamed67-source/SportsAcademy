CREATE DATABASE SportsAcademy;
GO
USE SportsAcademy;
GO

CREATE TABLE UserAccount (
    user_id        INT IDENTITY(1,1) PRIMARY KEY,
    username       VARCHAR(50) NOT NULL UNIQUE,
    password_hash  VARCHAR(100) NOT NULL,
    role           VARCHAR(20) NOT NULL
                   CHECK (role IN ('Administrator', 'Coach', 'Member')),
    is_active      BIT DEFAULT 1,
    created_at     DATETIME DEFAULT GETDATE(),
    last_login_at  DATETIME NULL
);

CREATE TABLE Member (
    member_id                INT IDENTITY(1,1) PRIMARY KEY,
    user_id                  INT NOT NULL UNIQUE,
    first_name               VARCHAR(50) NOT NULL,
    last_name                VARCHAR(50) NOT NULL,
    date_of_birth            DATE NOT NULL,       
    gender                   VARCHAR(10),
    email                    VARCHAR(100) UNIQUE,
    phone                    VARCHAR(20),
    address_street           VARCHAR(100),
    address_city             VARCHAR(50),
    address_governorate      VARCHAR(50),
    guardian_name            VARCHAR(100),        
    guardian_phone           VARCHAR(20),         
    emergency_contact_name   VARCHAR(100),
    emergency_contact_phone  VARCHAR(20),
    join_date                DATE DEFAULT GETDATE(),
    status                   VARCHAR(20) DEFAULT 'Active',
    FOREIGN KEY (user_id) REFERENCES UserAccount(user_id)
);

CREATE TABLE Coach (
    coach_id        INT IDENTITY(1,1) PRIMARY KEY,
    user_id         INT NOT NULL UNIQUE,
    first_name      VARCHAR(50) NOT NULL,
    last_name       VARCHAR(50) NOT NULL,
    email           VARCHAR(100) UNIQUE,
    phone           VARCHAR(20),
    qualifications  VARCHAR(500),
    hire_date       DATE DEFAULT GETDATE(),
    status          VARCHAR(20) DEFAULT 'Active',
    FOREIGN KEY (user_id) REFERENCES UserAccount(user_id)
);

CREATE TABLE Sport (
    sport_id         INT IDENTITY(1,1) PRIMARY KEY,
    sport_name       VARCHAR(50) NOT NULL UNIQUE,
    description      VARCHAR(300),
    has_rank_system  BIT DEFAULT 0,
    min_age          INT,
    is_active        BIT DEFAULT 1
);

CREATE TABLE CoachSport (
    coach_id       INT NOT NULL,
    sport_id       INT NOT NULL,
    assigned_on    DATE DEFAULT GETDATE(),
    is_head_coach  BIT DEFAULT 0,
    PRIMARY KEY (coach_id, sport_id),
    FOREIGN KEY (coach_id) REFERENCES Coach(coach_id),
    FOREIGN KEY (sport_id) REFERENCES Sport(sport_id)
);

CREATE TABLE SportEnrollment (
    enrollment_id  INT IDENTITY(1,1) PRIMARY KEY,
    member_id      INT NOT NULL,
    sport_id       INT NOT NULL,
    enrolled_on    DATE DEFAULT GETDATE(),
    status         VARCHAR(20) DEFAULT 'Active',
    UNIQUE (enrollment_id, sport_id),
    FOREIGN KEY (member_id) REFERENCES Member(member_id),
    FOREIGN KEY (sport_id) REFERENCES Sport(sport_id)
);

CREATE TABLE MembershipPlan (
    plan_id            INT IDENTITY(1,1) PRIMARY KEY,
    sport_id           INT NOT NULL,
    plan_name          VARCHAR(50) NOT NULL,
    duration_days      INT NOT NULL,
    price              DECIMAL(10,2) NOT NULL,
    sessions_per_week  INT,
    age_group          VARCHAR(20),
    is_active          BIT DEFAULT 1,
    UNIQUE (plan_id, sport_id),
    FOREIGN KEY (sport_id) REFERENCES Sport(sport_id)
);

CREATE TABLE Subscription (
    subscription_id  INT IDENTITY(1,1) PRIMARY KEY,
    enrollment_id    INT NOT NULL,
    plan_id          INT NOT NULL,
    sport_id         INT NOT NULL,
    start_date       DATE NOT NULL,
    end_date         DATE NOT NULL,
    status           VARCHAR(20) DEFAULT 'Active',
    price_charged    DECIMAL(10,2) NOT NULL,
    created_at       DATETIME DEFAULT GETDATE(),
    UNIQUE (subscription_id, sport_id),
    FOREIGN KEY (enrollment_id, sport_id) REFERENCES SportEnrollment(enrollment_id, sport_id),
    FOREIGN KEY (plan_id, sport_id) REFERENCES MembershipPlan(plan_id, sport_id)
);

CREATE TABLE Payment (
    payment_id       INT IDENTITY(1,1) PRIMARY KEY,
    subscription_id  INT NOT NULL,
    amount           DECIMAL(10,2) NOT NULL,
    payment_type     VARCHAR(10) DEFAULT 'Payment'
                     CHECK (payment_type IN ('Payment', 'Refund')),
    method           VARCHAR(20),
    status           VARCHAR(20) DEFAULT 'Completed'
                     CHECK (status IN ('Pending', 'Completed', 'Failed')),
    paid_at          DATETIME DEFAULT GETDATE(),
    reference_no     VARCHAR(50) NOT NULL UNIQUE,
    recorded_by      INT NOT NULL,
    notes            VARCHAR(300),
    FOREIGN KEY (subscription_id) REFERENCES Subscription(subscription_id),
    FOREIGN KEY (recorded_by) REFERENCES UserAccount(user_id)
);

CREATE TABLE Facility (
    facility_id           INT IDENTITY(1,1) PRIMARY KEY,
    facility_name         VARCHAR(50) NOT NULL UNIQUE,
    facility_type         VARCHAR(30),
    capacity              INT,
    location_description  VARCHAR(200),
    is_active             BIT DEFAULT 1
);

CREATE TABLE ClassSchedule (
    schedule_id     INT IDENTITY(1,1) PRIMARY KEY,
    sport_id        INT NOT NULL,
    coach_id        INT NOT NULL,
    facility_id     INT NOT NULL,
    class_name      VARCHAR(60) NOT NULL,
    day_of_week     VARCHAR(10) NOT NULL,
    start_time      TIME NOT NULL,
    end_time        TIME NOT NULL,
    age_group       VARCHAR(20),
    max_capacity    INT,
    effective_from  DATE,
    effective_to    DATE,
    status          VARCHAR(20) DEFAULT 'Active',
    UNIQUE (schedule_id, sport_id),
    FOREIGN KEY (sport_id) REFERENCES Sport(sport_id),
    FOREIGN KEY (coach_id) REFERENCES Coach(coach_id),
    FOREIGN KEY (facility_id) REFERENCES Facility(facility_id)
);

CREATE TABLE TrainingSession (
    session_id    INT IDENTITY(1,1) PRIMARY KEY,
    schedule_id   INT NOT NULL,
    sport_id      INT NOT NULL,
    coach_id      INT NOT NULL,
    facility_id   INT NOT NULL,
    session_date  DATE NOT NULL,
    start_time    TIME NOT NULL,
    end_time      TIME NOT NULL,
    status        VARCHAR(20) DEFAULT 'Scheduled',
    UNIQUE (session_id, sport_id),
    FOREIGN KEY (schedule_id, sport_id) REFERENCES ClassSchedule(schedule_id, sport_id),
    FOREIGN KEY (coach_id) REFERENCES Coach(coach_id),
    FOREIGN KEY (facility_id) REFERENCES Facility(facility_id)
);

CREATE TABLE Attendance (
    attendance_id         INT IDENTITY(1,1) PRIMARY KEY,
    session_id            INT NOT NULL,
    subscription_id       INT NOT NULL,
    sport_id              INT NOT NULL,
    attendance_status     VARCHAR(20) DEFAULT 'Present',
    check_in_time         DATETIME,
    recorded_by_coach_id  INT NOT NULL,
    recorded_at           DATETIME DEFAULT GETDATE(),
    remarks               VARCHAR(200),
    FOREIGN KEY (session_id, sport_id) REFERENCES TrainingSession(session_id, sport_id),
    FOREIGN KEY (subscription_id, sport_id) REFERENCES Subscription(subscription_id, sport_id),
    FOREIGN KEY (recorded_by_coach_id) REFERENCES Coach(coach_id)
);

CREATE TABLE RankOrSkillLevel (
    rank_id      INT IDENTITY(1,1) PRIMARY KEY,
    sport_id     INT NOT NULL,
    level_name   VARCHAR(50) NOT NULL,
    level_order  INT NOT NULL,
    description  VARCHAR(200),
    UNIQUE (rank_id, sport_id),
    FOREIGN KEY (sport_id) REFERENCES Sport(sport_id)
);

CREATE TABLE ProgressRecord (
    progress_id       INT IDENTITY(1,1) PRIMARY KEY,
    enrollment_id     INT NOT NULL,
    sport_id          INT NOT NULL,
    coach_id          INT NOT NULL,
    rank_id           INT NULL,                 -- optional
    assessment_date   DATE NOT NULL,
    skill_score       INT CHECK (skill_score BETWEEN 1 AND 10),
    coach_feedback    VARCHAR(500),
    areas_to_improve  VARCHAR(500),
    created_at        DATETIME DEFAULT GETDATE(),
    FOREIGN KEY (enrollment_id, sport_id) REFERENCES SportEnrollment(enrollment_id, sport_id),
    FOREIGN KEY (rank_id, sport_id) REFERENCES RankOrSkillLevel(rank_id, sport_id),
    FOREIGN KEY (coach_id) REFERENCES Coach(coach_id)
);
GO