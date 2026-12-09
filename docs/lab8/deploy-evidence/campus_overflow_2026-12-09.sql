-- MySQL dump 10.13  Distrib 8.0.39, for Linux (x86_64)
--
-- Host: localhost    Database: campus_overflow
-- ------------------------------------------------------
-- Server version	8.0.39

/*!40101 SET @OLD_CHARACTER_SET_CLIENT=@@CHARACTER_SET_CLIENT */;
/*!40101 SET @OLD_CHARACTER_SET_RESULTS=@@CHARACTER_SET_RESULTS */;
/*!40101 SET @OLD_COLLATION_CONNECTION=@@COLLATION_CONNECTION */;
/*!50503 SET NAMES utf8mb4 */;
/*!40103 SET @OLD_TIME_ZONE=@@TIME_ZONE */;
/*!40103 SET TIME_ZONE='+00:00' */;
/*!40014 SET @OLD_UNIQUE_CHECKS=@@UNIQUE_CHECKS, UNIQUE_CHECKS=0 */;
/*!40014 SET @OLD_FOREIGN_KEY_CHECKS=@@FOREIGN_KEY_CHECKS, FOREIGN_KEY_CHECKS=0 */;
/*!40101 SET @OLD_SQL_MODE=@@SQL_MODE, SQL_MODE='NO_AUTO_VALUE_ON_ZERO' */;
/*!40111 SET @OLD_SQL_NOTES=@@SQL_NOTES, SQL_NOTES=0 */;

--
-- Table structure for table `audit_log`
--

DROP TABLE IF EXISTS `audit_log`;
/*!40101 SET @saved_cs_client     = @@character_set_client */;
/*!50503 SET character_set_client = utf8mb4 */;
CREATE TABLE `audit_log` (
  `id` bigint NOT NULL AUTO_INCREMENT,
  `action` varchar(64) NOT NULL,
  `actor_id` bigint DEFAULT NULL,
  `target_type` varchar(32) DEFAULT NULL,
  `target_id` varchar(64) DEFAULT NULL,
  `detail` varchar(500) DEFAULT NULL,
  `created_at` datetime(6) NOT NULL,
  PRIMARY KEY (`id`),
  KEY `idx_audit_actor` (`actor_id`,`created_at`),
  KEY `idx_audit_action` (`action`,`created_at`)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_0900_ai_ci;
/*!40101 SET character_set_client = @saved_cs_client */;

--
-- Dumping data for table `audit_log`
--

LOCK TABLES `audit_log` WRITE;
/*!40000 ALTER TABLE `audit_log` DISABLE KEYS */;
/*!40000 ALTER TABLE `audit_log` ENABLE KEYS */;
UNLOCK TABLES;

--
-- Table structure for table `dis_notification`
--

DROP TABLE IF EXISTS `dis_notification`;
/*!40101 SET @saved_cs_client     = @@character_set_client */;
/*!50503 SET character_set_client = utf8mb4 */;
CREATE TABLE `dis_notification` (
  `id` bigint NOT NULL AUTO_INCREMENT,
  `recipient_id` bigint NOT NULL,
  `type` varchar(32) NOT NULL,
  `title` varchar(200) NOT NULL,
  `link` varchar(200) DEFAULT NULL,
  `source_event_id` varchar(64) NOT NULL,
  `is_read` tinyint(1) NOT NULL DEFAULT '0',
  `created_at` datetime(6) NOT NULL,
  PRIMARY KEY (`id`),
  UNIQUE KEY `uk_notification_event` (`source_event_id`,`recipient_id`),
  KEY `idx_notification_recipient` (`recipient_id`,`is_read`,`id`)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_0900_ai_ci;
/*!40101 SET character_set_client = @saved_cs_client */;

--
-- Dumping data for table `dis_notification`
--

LOCK TABLES `dis_notification` WRITE;
/*!40000 ALTER TABLE `dis_notification` DISABLE KEYS */;
/*!40000 ALTER TABLE `dis_notification` ENABLE KEYS */;
UNLOCK TABLES;

--
-- Table structure for table `dis_question_tag`
--

DROP TABLE IF EXISTS `dis_question_tag`;
/*!40101 SET @saved_cs_client     = @@character_set_client */;
/*!50503 SET character_set_client = utf8mb4 */;
CREATE TABLE `dis_question_tag` (
  `question_id` bigint NOT NULL,
  `tag` varchar(30) NOT NULL,
  PRIMARY KEY (`question_id`,`tag`),
  KEY `idx_dis_tag` (`tag`)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_0900_ai_ci;
/*!40101 SET character_set_client = @saved_cs_client */;

--
-- Dumping data for table `dis_question_tag`
--

LOCK TABLES `dis_question_tag` WRITE;
/*!40000 ALTER TABLE `dis_question_tag` DISABLE KEYS */;
/*!40000 ALTER TABLE `dis_question_tag` ENABLE KEYS */;
UNLOCK TABLES;

--
-- Table structure for table `dis_search_doc`
--

DROP TABLE IF EXISTS `dis_search_doc`;
/*!40101 SET @saved_cs_client     = @@character_set_client */;
/*!50503 SET character_set_client = utf8mb4 */;
CREATE TABLE `dis_search_doc` (
  `question_id` bigint NOT NULL,
  `course_id` bigint DEFAULT NULL,
  `author_id` bigint NOT NULL,
  `title` varchar(150) NOT NULL,
  `body_text` text NOT NULL COMMENT 'Markdown 转纯文本后的正文（截断至 2000 字）',
  `tag_count` int NOT NULL DEFAULT '0',
  `score` int NOT NULL DEFAULT '0',
  `answer_count` int NOT NULL DEFAULT '0',
  `accepted` tinyint(1) NOT NULL DEFAULT '0',
  `bounty_open` tinyint(1) NOT NULL DEFAULT '0',
  `deleted` tinyint(1) NOT NULL DEFAULT '0',
  `created_at` datetime(6) NOT NULL,
  `last_activity_at` datetime(6) NOT NULL,
  PRIMARY KEY (`question_id`),
  KEY `idx_doc_created` (`deleted`,`created_at`),
  KEY `idx_doc_course` (`course_id`,`deleted`,`created_at`),
  KEY `idx_doc_activity` (`deleted`,`last_activity_at`),
  KEY `idx_doc_score` (`deleted`,`score`),
  FULLTEXT KEY `ft_doc` (`title`,`body_text`) /*!50100 WITH PARSER `ngram` */ 
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_0900_ai_ci;
/*!40101 SET character_set_client = @saved_cs_client */;

--
-- Dumping data for table `dis_search_doc`
--

LOCK TABLES `dis_search_doc` WRITE;
/*!40000 ALTER TABLE `dis_search_doc` DISABLE KEYS */;
/*!40000 ALTER TABLE `dis_search_doc` ENABLE KEYS */;
UNLOCK TABLES;

--
-- Table structure for table `flyway_schema_history`
--

DROP TABLE IF EXISTS `flyway_schema_history`;
/*!40101 SET @saved_cs_client     = @@character_set_client */;
/*!50503 SET character_set_client = utf8mb4 */;
CREATE TABLE `flyway_schema_history` (
  `installed_rank` int NOT NULL,
  `version` varchar(50) DEFAULT NULL,
  `description` varchar(200) NOT NULL,
  `type` varchar(20) NOT NULL,
  `script` varchar(1000) NOT NULL,
  `checksum` int DEFAULT NULL,
  `installed_by` varchar(100) NOT NULL,
  `installed_on` timestamp NOT NULL DEFAULT CURRENT_TIMESTAMP,
  `execution_time` int NOT NULL,
  `success` tinyint(1) NOT NULL,
  PRIMARY KEY (`installed_rank`),
  KEY `flyway_schema_history_s_idx` (`success`)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_0900_ai_ci;
/*!40101 SET character_set_client = @saved_cs_client */;

--
-- Dumping data for table `flyway_schema_history`
--

LOCK TABLES `flyway_schema_history` WRITE;
/*!40000 ALTER TABLE `flyway_schema_history` DISABLE KEYS */;
INSERT INTO `flyway_schema_history` VALUES (1,'202609010001','platform init','SQL','V202609010001__platform_init.sql',672724226,'campus','2026-12-09 02:13:33',63,1),(2,'202609010100','identity init','SQL','V202609010100__identity_init.sql',-671240253,'campus','2026-12-09 02:13:33',68,1),(3,'202609010200','qa init','SQL','V202609010200__qa_init.sql',2004670639,'campus','2026-12-09 02:13:33',108,1),(4,'202609010300','reputation init','SQL','V202609010300__reputation_init.sql',1459959222,'campus','2026-12-09 02:13:33',77,1),(5,'202609010400','discovery init','SQL','V202609010400__discovery_init.sql',83913722,'campus','2026-12-09 02:13:33',134,1);
/*!40000 ALTER TABLE `flyway_schema_history` ENABLE KEYS */;
UNLOCK TABLES;

--
-- Table structure for table `id_course`
--

DROP TABLE IF EXISTS `id_course`;
/*!40101 SET @saved_cs_client     = @@character_set_client */;
/*!50503 SET character_set_client = utf8mb4 */;
CREATE TABLE `id_course` (
  `id` bigint NOT NULL AUTO_INCREMENT,
  `code` varchar(20) NOT NULL,
  `name` varchar(50) NOT NULL,
  `term` varchar(20) NOT NULL,
  `teacher_id` bigint NOT NULL,
  `created_at` datetime(6) NOT NULL,
  PRIMARY KEY (`id`),
  UNIQUE KEY `uk_course_code_term` (`code`,`term`)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_0900_ai_ci;
/*!40101 SET character_set_client = @saved_cs_client */;

--
-- Dumping data for table `id_course`
--

LOCK TABLES `id_course` WRITE;
/*!40000 ALTER TABLE `id_course` DISABLE KEYS */;
/*!40000 ALTER TABLE `id_course` ENABLE KEYS */;
UNLOCK TABLES;

--
-- Table structure for table `id_course_member`
--

DROP TABLE IF EXISTS `id_course_member`;
/*!40101 SET @saved_cs_client     = @@character_set_client */;
/*!50503 SET character_set_client = utf8mb4 */;
CREATE TABLE `id_course_member` (
  `id` bigint NOT NULL AUTO_INCREMENT,
  `course_id` bigint NOT NULL,
  `user_id` bigint NOT NULL,
  `role` varchar(16) NOT NULL,
  `joined_at` datetime(6) NOT NULL,
  PRIMARY KEY (`id`),
  UNIQUE KEY `uk_member` (`course_id`,`user_id`),
  KEY `idx_member_user` (`user_id`)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_0900_ai_ci;
/*!40101 SET character_set_client = @saved_cs_client */;

--
-- Dumping data for table `id_course_member`
--

LOCK TABLES `id_course_member` WRITE;
/*!40000 ALTER TABLE `id_course_member` DISABLE KEYS */;
/*!40000 ALTER TABLE `id_course_member` ENABLE KEYS */;
UNLOCK TABLES;

--
-- Table structure for table `id_user`
--

DROP TABLE IF EXISTS `id_user`;
/*!40101 SET @saved_cs_client     = @@character_set_client */;
/*!50503 SET character_set_client = utf8mb4 */;
CREATE TABLE `id_user` (
  `id` bigint NOT NULL AUTO_INCREMENT,
  `username` varchar(20) NOT NULL COMMENT '学号/工号（个人信息，不对外展示）',
  `display_name` varchar(20) NOT NULL COMMENT '公开昵称，用于 @提及',
  `email_cipher` varchar(255) NOT NULL COMMENT 'AES-GCM 密文',
  `email_hash` varchar(64) NOT NULL COMMENT 'HMAC-SHA256 摘要，用于唯一性',
  `password_hash` varchar(100) NOT NULL,
  `role` varchar(16) NOT NULL,
  `status` varchar(16) NOT NULL,
  `verified` tinyint(1) NOT NULL DEFAULT '0',
  `college` varchar(50) DEFAULT NULL,
  `class_name` varchar(50) DEFAULT NULL,
  `created_at` datetime(6) NOT NULL,
  `version` bigint NOT NULL DEFAULT '0',
  PRIMARY KEY (`id`),
  UNIQUE KEY `uk_user_username` (`username`),
  UNIQUE KEY `uk_user_display_name` (`display_name`),
  UNIQUE KEY `uk_user_email_hash` (`email_hash`),
  KEY `idx_user_verified` (`verified`,`created_at`)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_0900_ai_ci;
/*!40101 SET character_set_client = @saved_cs_client */;

--
-- Dumping data for table `id_user`
--

LOCK TABLES `id_user` WRITE;
/*!40000 ALTER TABLE `id_user` DISABLE KEYS */;
/*!40000 ALTER TABLE `id_user` ENABLE KEYS */;
UNLOCK TABLES;

--
-- Table structure for table `outbox_event`
--

DROP TABLE IF EXISTS `outbox_event`;
/*!40101 SET @saved_cs_client     = @@character_set_client */;
/*!50503 SET character_set_client = utf8mb4 */;
CREATE TABLE `outbox_event` (
  `id` bigint NOT NULL AUTO_INCREMENT,
  `event_id` varchar(64) NOT NULL,
  `event_type` varchar(200) NOT NULL COMMENT '事件类全限定名（用于反序列化）',
  `payload` mediumtext NOT NULL COMMENT '事件 JSON',
  `occurred_at` datetime(6) NOT NULL,
  `created_at` datetime(6) NOT NULL,
  `published_at` datetime(6) DEFAULT NULL COMMENT '非空表示已成功投递',
  `attempts` int NOT NULL DEFAULT '0',
  `locked_until` datetime(6) DEFAULT NULL COMMENT '租约到期时间，防止多实例重复投递',
  `locked_by` varchar(40) DEFAULT NULL,
  `last_error` varchar(500) DEFAULT NULL,
  PRIMARY KEY (`id`),
  UNIQUE KEY `uk_outbox_event_id` (`event_id`),
  KEY `idx_outbox_pending` (`published_at`,`attempts`,`locked_until`,`id`)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_0900_ai_ci;
/*!40101 SET character_set_client = @saved_cs_client */;

--
-- Dumping data for table `outbox_event`
--

LOCK TABLES `outbox_event` WRITE;
/*!40000 ALTER TABLE `outbox_event` DISABLE KEYS */;
/*!40000 ALTER TABLE `outbox_event` ENABLE KEYS */;
UNLOCK TABLES;

--
-- Table structure for table `processed_event`
--

DROP TABLE IF EXISTS `processed_event`;
/*!40101 SET @saved_cs_client     = @@character_set_client */;
/*!50503 SET character_set_client = utf8mb4 */;
CREATE TABLE `processed_event` (
  `event_id` varchar(64) NOT NULL,
  `consumer` varchar(64) NOT NULL COMMENT '消费者标识，同一事件可被多个消费者各处理一次',
  `processed_at` datetime(6) NOT NULL,
  PRIMARY KEY (`event_id`,`consumer`)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_0900_ai_ci;
/*!40101 SET character_set_client = @saved_cs_client */;

--
-- Dumping data for table `processed_event`
--

LOCK TABLES `processed_event` WRITE;
/*!40000 ALTER TABLE `processed_event` DISABLE KEYS */;
/*!40000 ALTER TABLE `processed_event` ENABLE KEYS */;
UNLOCK TABLES;

--
-- Table structure for table `qa_answer`
--

DROP TABLE IF EXISTS `qa_answer`;
/*!40101 SET @saved_cs_client     = @@character_set_client */;
/*!50503 SET character_set_client = utf8mb4 */;
CREATE TABLE `qa_answer` (
  `id` bigint NOT NULL AUTO_INCREMENT,
  `question_id` bigint NOT NULL,
  `author_id` bigint NOT NULL,
  `body` mediumtext NOT NULL,
  `score` int NOT NULL DEFAULT '0',
  `endorsed_by` bigint DEFAULT NULL COMMENT '教师认证人',
  `created_at` datetime(6) NOT NULL,
  `updated_at` datetime(6) NOT NULL,
  `deleted_at` datetime(6) DEFAULT NULL,
  `version` bigint NOT NULL DEFAULT '0',
  PRIMARY KEY (`id`),
  KEY `idx_answer_question` (`question_id`,`deleted_at`),
  KEY `idx_answer_author` (`author_id`)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_0900_ai_ci;
/*!40101 SET character_set_client = @saved_cs_client */;

--
-- Dumping data for table `qa_answer`
--

LOCK TABLES `qa_answer` WRITE;
/*!40000 ALTER TABLE `qa_answer` DISABLE KEYS */;
/*!40000 ALTER TABLE `qa_answer` ENABLE KEYS */;
UNLOCK TABLES;

--
-- Table structure for table `qa_comment`
--

DROP TABLE IF EXISTS `qa_comment`;
/*!40101 SET @saved_cs_client     = @@character_set_client */;
/*!50503 SET character_set_client = utf8mb4 */;
CREATE TABLE `qa_comment` (
  `id` bigint NOT NULL AUTO_INCREMENT,
  `target_type` varchar(16) NOT NULL,
  `target_id` bigint NOT NULL,
  `question_id` bigint NOT NULL,
  `author_id` bigint NOT NULL,
  `parent_id` bigint DEFAULT NULL,
  `body` varchar(600) NOT NULL,
  `created_at` datetime(6) NOT NULL,
  PRIMARY KEY (`id`),
  KEY `idx_comment_question` (`question_id`)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_0900_ai_ci;
/*!40101 SET character_set_client = @saved_cs_client */;

--
-- Dumping data for table `qa_comment`
--

LOCK TABLES `qa_comment` WRITE;
/*!40000 ALTER TABLE `qa_comment` DISABLE KEYS */;
/*!40000 ALTER TABLE `qa_comment` ENABLE KEYS */;
UNLOCK TABLES;

--
-- Table structure for table `qa_question`
--

DROP TABLE IF EXISTS `qa_question`;
/*!40101 SET @saved_cs_client     = @@character_set_client */;
/*!50503 SET character_set_client = utf8mb4 */;
CREATE TABLE `qa_question` (
  `id` bigint NOT NULL AUTO_INCREMENT,
  `author_id` bigint NOT NULL COMMENT '逻辑引用 id_user.id（跨上下文，不建外键）',
  `course_id` bigint DEFAULT NULL COMMENT '逻辑引用 id_course.id',
  `title` varchar(150) NOT NULL,
  `body` mediumtext NOT NULL,
  `accepted_answer_id` bigint DEFAULT NULL,
  `score` int NOT NULL DEFAULT '0',
  `answer_count` int NOT NULL DEFAULT '0',
  `view_count` int NOT NULL DEFAULT '0',
  `created_at` datetime(6) NOT NULL,
  `updated_at` datetime(6) NOT NULL,
  `deleted_at` datetime(6) DEFAULT NULL COMMENT '软删除（ADR-006）',
  `version` bigint NOT NULL DEFAULT '0',
  PRIMARY KEY (`id`),
  KEY `idx_question_created` (`deleted_at`,`created_at`),
  KEY `idx_question_course` (`course_id`,`deleted_at`,`created_at`),
  KEY `idx_question_author` (`author_id`)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_0900_ai_ci;
/*!40101 SET character_set_client = @saved_cs_client */;

--
-- Dumping data for table `qa_question`
--

LOCK TABLES `qa_question` WRITE;
/*!40000 ALTER TABLE `qa_question` DISABLE KEYS */;
/*!40000 ALTER TABLE `qa_question` ENABLE KEYS */;
UNLOCK TABLES;

--
-- Table structure for table `qa_question_tag`
--

DROP TABLE IF EXISTS `qa_question_tag`;
/*!40101 SET @saved_cs_client     = @@character_set_client */;
/*!50503 SET character_set_client = utf8mb4 */;
CREATE TABLE `qa_question_tag` (
  `question_id` bigint NOT NULL,
  `tag` varchar(30) NOT NULL,
  PRIMARY KEY (`question_id`,`tag`),
  KEY `idx_question_tag_tag` (`tag`)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_0900_ai_ci;
/*!40101 SET character_set_client = @saved_cs_client */;

--
-- Dumping data for table `qa_question_tag`
--

LOCK TABLES `qa_question_tag` WRITE;
/*!40000 ALTER TABLE `qa_question_tag` DISABLE KEYS */;
/*!40000 ALTER TABLE `qa_question_tag` ENABLE KEYS */;
UNLOCK TABLES;

--
-- Table structure for table `qa_tag`
--

DROP TABLE IF EXISTS `qa_tag`;
/*!40101 SET @saved_cs_client     = @@character_set_client */;
/*!50503 SET character_set_client = utf8mb4 */;
CREATE TABLE `qa_tag` (
  `name` varchar(30) NOT NULL,
  `question_count` int NOT NULL DEFAULT '0',
  PRIMARY KEY (`name`),
  KEY `idx_tag_count` (`question_count`)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_0900_ai_ci;
/*!40101 SET character_set_client = @saved_cs_client */;

--
-- Dumping data for table `qa_tag`
--

LOCK TABLES `qa_tag` WRITE;
/*!40000 ALTER TABLE `qa_tag` DISABLE KEYS */;
/*!40000 ALTER TABLE `qa_tag` ENABLE KEYS */;
UNLOCK TABLES;

--
-- Table structure for table `qa_vote`
--

DROP TABLE IF EXISTS `qa_vote`;
/*!40101 SET @saved_cs_client     = @@character_set_client */;
/*!50503 SET character_set_client = utf8mb4 */;
CREATE TABLE `qa_vote` (
  `id` bigint NOT NULL AUTO_INCREMENT,
  `voter_id` bigint NOT NULL,
  `target_type` varchar(16) NOT NULL,
  `target_id` bigint NOT NULL,
  `value` int NOT NULL,
  `updated_at` datetime(6) NOT NULL,
  PRIMARY KEY (`id`),
  UNIQUE KEY `uk_vote` (`voter_id`,`target_type`,`target_id`)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_0900_ai_ci;
/*!40101 SET character_set_client = @saved_cs_client */;

--
-- Dumping data for table `qa_vote`
--

LOCK TABLES `qa_vote` WRITE;
/*!40000 ALTER TABLE `qa_vote` DISABLE KEYS */;
/*!40000 ALTER TABLE `qa_vote` ENABLE KEYS */;
UNLOCK TABLES;

--
-- Table structure for table `rep_account`
--

DROP TABLE IF EXISTS `rep_account`;
/*!40101 SET @saved_cs_client     = @@character_set_client */;
/*!50503 SET character_set_client = utf8mb4 */;
CREATE TABLE `rep_account` (
  `user_id` bigint NOT NULL,
  `reputation` int NOT NULL DEFAULT '0' COMMENT '恒等于 rep_ledger 中该用户 delta 之和',
  `available_points` int NOT NULL DEFAULT '0' COMMENT '可用悬赏积分',
  `frozen_points` int NOT NULL DEFAULT '0' COMMENT '冻结中的悬赏积分',
  `version` bigint NOT NULL DEFAULT '0',
  PRIMARY KEY (`user_id`),
  KEY `idx_account_reputation` (`reputation`)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_0900_ai_ci;
/*!40101 SET character_set_client = @saved_cs_client */;

--
-- Dumping data for table `rep_account`
--

LOCK TABLES `rep_account` WRITE;
/*!40000 ALTER TABLE `rep_account` DISABLE KEYS */;
/*!40000 ALTER TABLE `rep_account` ENABLE KEYS */;
UNLOCK TABLES;

--
-- Table structure for table `rep_badge`
--

DROP TABLE IF EXISTS `rep_badge`;
/*!40101 SET @saved_cs_client     = @@character_set_client */;
/*!50503 SET character_set_client = utf8mb4 */;
CREATE TABLE `rep_badge` (
  `id` bigint NOT NULL AUTO_INCREMENT,
  `user_id` bigint NOT NULL,
  `badge_code` varchar(32) NOT NULL,
  `awarded_at` datetime(6) NOT NULL,
  PRIMARY KEY (`id`),
  UNIQUE KEY `uk_badge` (`user_id`,`badge_code`)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_0900_ai_ci;
/*!40101 SET character_set_client = @saved_cs_client */;

--
-- Dumping data for table `rep_badge`
--

LOCK TABLES `rep_badge` WRITE;
/*!40000 ALTER TABLE `rep_badge` DISABLE KEYS */;
/*!40000 ALTER TABLE `rep_badge` ENABLE KEYS */;
UNLOCK TABLES;

--
-- Table structure for table `rep_bounty`
--

DROP TABLE IF EXISTS `rep_bounty`;
/*!40101 SET @saved_cs_client     = @@character_set_client */;
/*!50503 SET character_set_client = utf8mb4 */;
CREATE TABLE `rep_bounty` (
  `id` bigint NOT NULL AUTO_INCREMENT,
  `question_id` bigint NOT NULL,
  `sponsor_id` bigint NOT NULL,
  `points` int NOT NULL,
  `status` varchar(16) NOT NULL,
  `created_at` datetime(6) NOT NULL,
  `expires_at` datetime(6) NOT NULL,
  `winner_id` bigint DEFAULT NULL,
  `answer_id` bigint DEFAULT NULL,
  `closed_at` datetime(6) DEFAULT NULL,
  `version` bigint NOT NULL DEFAULT '0',
  PRIMARY KEY (`id`),
  KEY `idx_bounty_question` (`question_id`,`status`),
  KEY `idx_bounty_due` (`status`,`expires_at`)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_0900_ai_ci;
/*!40101 SET character_set_client = @saved_cs_client */;

--
-- Dumping data for table `rep_bounty`
--

LOCK TABLES `rep_bounty` WRITE;
/*!40000 ALTER TABLE `rep_bounty` DISABLE KEYS */;
/*!40000 ALTER TABLE `rep_bounty` ENABLE KEYS */;
UNLOCK TABLES;

--
-- Table structure for table `rep_ledger`
--

DROP TABLE IF EXISTS `rep_ledger`;
/*!40101 SET @saved_cs_client     = @@character_set_client */;
/*!50503 SET character_set_client = utf8mb4 */;
CREATE TABLE `rep_ledger` (
  `id` bigint NOT NULL AUTO_INCREMENT,
  `user_id` bigint NOT NULL,
  `event_id` varchar(64) NOT NULL COMMENT '来源事件 ID（幂等键）',
  `reason` varchar(32) NOT NULL,
  `delta` int NOT NULL,
  `ref_type` varchar(16) DEFAULT NULL,
  `ref_id` bigint NOT NULL,
  `created_at` datetime(6) NOT NULL,
  PRIMARY KEY (`id`),
  UNIQUE KEY `uk_ledger_event` (`event_id`,`user_id`,`reason`),
  KEY `idx_ledger_user` (`user_id`,`id`),
  KEY `idx_ledger_user_reason` (`user_id`,`reason`,`created_at`)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_0900_ai_ci;
/*!40101 SET character_set_client = @saved_cs_client */;

--
-- Dumping data for table `rep_ledger`
--

LOCK TABLES `rep_ledger` WRITE;
/*!40000 ALTER TABLE `rep_ledger` DISABLE KEYS */;
/*!40000 ALTER TABLE `rep_ledger` ENABLE KEYS */;
UNLOCK TABLES;
/*!40103 SET TIME_ZONE=@OLD_TIME_ZONE */;

/*!40101 SET SQL_MODE=@OLD_SQL_MODE */;
/*!40014 SET FOREIGN_KEY_CHECKS=@OLD_FOREIGN_KEY_CHECKS */;
/*!40014 SET UNIQUE_CHECKS=@OLD_UNIQUE_CHECKS */;
/*!40101 SET CHARACTER_SET_CLIENT=@OLD_CHARACTER_SET_CLIENT */;
/*!40101 SET CHARACTER_SET_RESULTS=@OLD_CHARACTER_SET_RESULTS */;
/*!40101 SET COLLATION_CONNECTION=@OLD_COLLATION_CONNECTION */;
/*!40111 SET SQL_NOTES=@OLD_SQL_NOTES */;

-- Dump completed on 2026-12-09  2:16:16
