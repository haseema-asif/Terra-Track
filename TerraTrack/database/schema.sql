-- TerraTrack initial MySQL schema (review and run in a dedicated development database).
CREATE DATABASE IF NOT EXISTS terratrack CHARACTER SET utf8mb4 COLLATE utf8mb4_unicode_ci;
USE terratrack;

CREATE TABLE Users (
  UserId BIGINT PRIMARY KEY AUTO_INCREMENT,
  FullName VARCHAR(120) NOT NULL,
  Email VARCHAR(190) NOT NULL UNIQUE,
  PasswordHash VARCHAR(255) NOT NULL,
  Role ENUM('Administrator','Planner','FieldStaff') NOT NULL,
  IsActive BOOLEAN NOT NULL DEFAULT TRUE,
  CreatedAtUtc DATETIME(6) NOT NULL DEFAULT CURRENT_TIMESTAMP(6)
);

CREATE TABLE Customers (
  CustomerId BIGINT PRIMARY KEY AUTO_INCREMENT,
  Name VARCHAR(160) NOT NULL,
  ContactName VARCHAR(120) NULL,
  Email VARCHAR(190) NULL,
  Phone VARCHAR(40) NULL,
  CreatedAtUtc DATETIME(6) NOT NULL DEFAULT CURRENT_TIMESTAMP(6)
);

CREATE TABLE Sites (
  SiteId BIGINT PRIMARY KEY AUTO_INCREMENT,
  CustomerId BIGINT NOT NULL,
  SiteName VARCHAR(160) NOT NULL,
  Address VARCHAR(500) NOT NULL,
  Latitude DECIMAL(10,7) NOT NULL,
  Longitude DECIMAL(10,7) NOT NULL,
  ContactName VARCHAR(120) NULL,
  ContactPhone VARCHAR(40) NULL,
  CONSTRAINT FK_Sites_Customers FOREIGN KEY (CustomerId) REFERENCES Customers(CustomerId)
);

CREATE TABLE Jobs (
  JobId BIGINT PRIMARY KEY AUTO_INCREMENT,
  Title VARCHAR(180) NOT NULL,
  Description TEXT NULL,
  SiteId BIGINT NOT NULL,
  ScheduledDate DATE NOT NULL,
  WindowStart TIME NOT NULL,
  WindowEnd TIME NOT NULL,
  Priority ENUM('Low','Normal','High','Urgent') NOT NULL DEFAULT 'Normal',
  AssignedStaffId BIGINT NULL,
  Status ENUM('Created','Assigned','Started','Completed','Failed') NOT NULL DEFAULT 'Created',
  FailureReason VARCHAR(1000) NULL,
  RowVersion BIGINT NOT NULL DEFAULT 1,
  CreatedAtUtc DATETIME(6) NOT NULL DEFAULT CURRENT_TIMESTAMP(6),
  UpdatedAtUtc DATETIME(6) NOT NULL DEFAULT CURRENT_TIMESTAMP(6) ON UPDATE CURRENT_TIMESTAMP(6),
  CONSTRAINT FK_Jobs_Sites FOREIGN KEY (SiteId) REFERENCES Sites(SiteId),
  CONSTRAINT FK_Jobs_AssignedStaff FOREIGN KEY (AssignedStaffId) REFERENCES Users(UserId),
  INDEX IX_Jobs_DateStatus (ScheduledDate, Status),
  INDEX IX_Jobs_StaffDate (AssignedStaffId, ScheduledDate)
);

CREATE TABLE JobStatusHistory (
  JobStatusHistoryId BIGINT PRIMARY KEY AUTO_INCREMENT,
  JobId BIGINT NOT NULL,
  OldStatus ENUM('Created','Assigned','Started','Completed','Failed') NULL,
  NewStatus ENUM('Created','Assigned','Started','Completed','Failed') NOT NULL,
  ChangedByUserId BIGINT NOT NULL,
  FailureReason VARCHAR(1000) NULL,
  ChangedAtUtc DATETIME(6) NOT NULL DEFAULT CURRENT_TIMESTAMP(6),
  CONSTRAINT FK_JobStatusHistory_Jobs FOREIGN KEY (JobId) REFERENCES Jobs(JobId),
  CONSTRAINT FK_JobStatusHistory_Users FOREIGN KEY (ChangedByUserId) REFERENCES Users(UserId),
  INDEX IX_JobStatusHistory_JobTime (JobId, ChangedAtUtc)
);

CREATE TABLE JobReports (
  JobReportId BIGINT PRIMARY KEY AUTO_INCREMENT,
  JobId BIGINT NOT NULL,
  SubmittedByUserId BIGINT NOT NULL,
  Notes TEXT NOT NULL,
  SignatureStorageKey VARCHAR(500) NOT NULL,
  ClientSubmissionId CHAR(36) NOT NULL UNIQUE,
  SubmittedAtUtc DATETIME(6) NOT NULL DEFAULT CURRENT_TIMESTAMP(6),
  CONSTRAINT FK_JobReports_Jobs FOREIGN KEY (JobId) REFERENCES Jobs(JobId),
  CONSTRAINT FK_JobReports_Users FOREIGN KEY (SubmittedByUserId) REFERENCES Users(UserId)
);

CREATE TABLE JobReportPhotos (
  JobReportPhotoId BIGINT PRIMARY KEY AUTO_INCREMENT,
  JobReportId BIGINT NOT NULL,
  StorageKey VARCHAR(500) NOT NULL,
  UploadedAtUtc DATETIME(6) NOT NULL DEFAULT CURRENT_TIMESTAMP(6),
  CONSTRAINT FK_JobReportPhotos_Reports FOREIGN KEY (JobReportId) REFERENCES JobReports(JobReportId)
);

CREATE TABLE StaffDutySessions (
  StaffDutySessionId BIGINT PRIMARY KEY AUTO_INCREMENT,
  StaffUserId BIGINT NOT NULL,
  StartedAtUtc DATETIME(6) NOT NULL,
  EndedAtUtc DATETIME(6) NULL,
  CONSTRAINT FK_StaffDutySessions_Users FOREIGN KEY (StaffUserId) REFERENCES Users(UserId),
  INDEX IX_StaffDutySessions_StaffEnd (StaffUserId, EndedAtUtc)
);

CREATE TABLE LocationPings (
  LocationPingId BIGINT PRIMARY KEY AUTO_INCREMENT,
  StaffDutySessionId BIGINT NOT NULL,
  StaffUserId BIGINT NOT NULL,
  Latitude DECIMAL(10,7) NOT NULL,
  Longitude DECIMAL(10,7) NOT NULL,
  AccuracyMeters DECIMAL(8,2) NULL,
  RecordedAtUtc DATETIME(6) NOT NULL,
  CONSTRAINT FK_LocationPings_DutySession FOREIGN KEY (StaffDutySessionId) REFERENCES StaffDutySessions(StaffDutySessionId),
  CONSTRAINT FK_LocationPings_Users FOREIGN KEY (StaffUserId) REFERENCES Users(UserId),
  INDEX IX_LocationPings_StaffTime (StaffUserId, RecordedAtUtc)
);
