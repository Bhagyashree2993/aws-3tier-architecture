-- Database and table for the feedback application (from DB.md)
CREATE DATABASE IF NOT EXISTS feedbackdb;
USE feedbackdb;

CREATE TABLE IF NOT EXISTS feedback (
    id       INT AUTO_INCREMENT PRIMARY KEY,
    name     VARCHAR(100),
    email    VARCHAR(100),
    feedback TEXT,
    created  TIMESTAMP DEFAULT CURRENT_TIMESTAMP
);

-- Verify
SHOW TABLES;
DESCRIBE feedback;
-- SELECT * FROM feedback;
