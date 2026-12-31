-- MySQL dump 10.13  Distrib 8.0.46, for Linux (x86_64)
--
-- Host: 127.0.0.1    Database: Next-laravel
-- ------------------------------------------------------
-- Server version	8.0.46-0ubuntu0.24.04.6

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
  `id` bigint unsigned NOT NULL AUTO_INCREMENT,
  `actor_user_id` bigint unsigned DEFAULT NULL,
  `entity_type` varchar(64) COLLATE utf8mb4_unicode_ci NOT NULL,
  `entity_id` bigint unsigned DEFAULT NULL,
  `action` varchar(64) COLLATE utf8mb4_unicode_ci NOT NULL,
  `old_data` json DEFAULT NULL,
  `new_data` json DEFAULT NULL,
  `ip_address` varchar(64) COLLATE utf8mb4_unicode_ci DEFAULT NULL,
  `created_at` timestamp NOT NULL DEFAULT CURRENT_TIMESTAMP,
  PRIMARY KEY (`id`),
  KEY `audit_log_actor_user_id_foreign` (`actor_user_id`),
  KEY `idx_audit_entity` (`entity_type`,`entity_id`,`created_at`),
  CONSTRAINT `audit_log_actor_user_id_foreign` FOREIGN KEY (`actor_user_id`) REFERENCES `users` (`id`) ON DELETE SET NULL
) ENGINE=InnoDB AUTO_INCREMENT=7 DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;
/*!40101 SET character_set_client = @saved_cs_client */;

--
-- Dumping data for table `audit_log`
--

LOCK TABLES `audit_log` WRITE;
/*!40000 ALTER TABLE `audit_log` DISABLE KEYS */;
INSERT INTO `audit_log` VALUES (1,1,'ORDER',1,'STATUS_CHANGE','{\"status\": \"PENDING\"}','{\"status\": \"PAID\"}','127.0.0.1','2026-12-31 05:43:23'),(2,1,'ORDER',1,'STATUS_CHANGE','{\"status\": \"PAID\"}','{\"status\": \"SHIPPED\"}','127.0.0.1','2026-12-31 05:43:44'),(3,1,'ORDER',1,'STATUS_CHANGE','{\"status\": \"SHIPPED\"}','{\"status\": \"DELIVERED\"}','127.0.0.1','2026-12-31 05:44:28'),(4,1,'ORDER',1,'STATUS_CHANGE','{\"status\": \"DELIVERED\"}','{\"status\": \"DELIVERED\"}','127.0.0.1','2026-12-31 05:44:28'),(5,1,'ORDER',2,'STATUS_CHANGE','{\"status\": \"PENDING\"}','{\"status\": \"DELIVERED\"}','127.0.0.1','2026-12-31 05:47:30'),(6,1,'ORDER',2,'STATUS_CHANGE','{\"status\": \"DELIVERED\"}','{\"status\": \"DELIVERED\"}','127.0.0.1','2026-12-31 05:47:30');
/*!40000 ALTER TABLE `audit_log` ENABLE KEYS */;
UNLOCK TABLES;

--
-- Table structure for table `cart_items`
--

DROP TABLE IF EXISTS `cart_items`;
/*!40101 SET @saved_cs_client     = @@character_set_client */;
/*!50503 SET character_set_client = utf8mb4 */;
CREATE TABLE `cart_items` (
  `id` bigint unsigned NOT NULL AUTO_INCREMENT,
  `cart_id` bigint unsigned NOT NULL,
  `product_id` bigint unsigned NOT NULL,
  `quantity` int NOT NULL,
  `unit_price` decimal(18,2) NOT NULL,
  `created_at` timestamp NOT NULL DEFAULT CURRENT_TIMESTAMP,
  PRIMARY KEY (`id`),
  UNIQUE KEY `uk_cart_product` (`cart_id`,`product_id`),
  KEY `cart_items_product_id_foreign` (`product_id`),
  CONSTRAINT `cart_items_cart_id_foreign` FOREIGN KEY (`cart_id`) REFERENCES `carts` (`id`) ON DELETE CASCADE,
  CONSTRAINT `cart_items_product_id_foreign` FOREIGN KEY (`product_id`) REFERENCES `products` (`id`) ON DELETE RESTRICT
) ENGINE=InnoDB AUTO_INCREMENT=5 DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;
/*!40101 SET character_set_client = @saved_cs_client */;

--
-- Dumping data for table `cart_items`
--

LOCK TABLES `cart_items` WRITE;
/*!40000 ALTER TABLE `cart_items` DISABLE KEYS */;
INSERT INTO `cart_items` VALUES (1,2,111,1,69.00,'2026-12-31 05:33:22');
/*!40000 ALTER TABLE `cart_items` ENABLE KEYS */;
UNLOCK TABLES;

--
-- Table structure for table `carts`
--

DROP TABLE IF EXISTS `carts`;
/*!40101 SET @saved_cs_client     = @@character_set_client */;
/*!50503 SET character_set_client = utf8mb4 */;
CREATE TABLE `carts` (
  `id` bigint unsigned NOT NULL AUTO_INCREMENT,
  `user_id` bigint unsigned DEFAULT NULL,
  `session_id` varchar(128) COLLATE utf8mb4_unicode_ci DEFAULT NULL,
  `status` enum('ACTIVE','ABANDONED','CHECKED_OUT') COLLATE utf8mb4_unicode_ci NOT NULL DEFAULT 'ACTIVE',
  `created_at` timestamp NULL DEFAULT NULL,
  `updated_at` timestamp NULL DEFAULT NULL,
  PRIMARY KEY (`id`),
  UNIQUE KEY `carts_session_id_unique` (`session_id`),
  KEY `carts_user_id_foreign` (`user_id`),
  CONSTRAINT `carts_user_id_foreign` FOREIGN KEY (`user_id`) REFERENCES `users` (`id`) ON DELETE SET NULL
) ENGINE=InnoDB AUTO_INCREMENT=5 DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;
/*!40101 SET character_set_client = @saved_cs_client */;

--
-- Dumping data for table `carts`
--

LOCK TABLES `carts` WRITE;
/*!40000 ALTER TABLE `carts` DISABLE KEYS */;
INSERT INTO `carts` VALUES (1,2,NULL,'CHECKED_OUT','2026-12-30 08:46:42','2026-12-31 05:36:44'),(2,3,NULL,'ACTIVE','2026-12-31 05:33:16','2026-12-31 05:33:16'),(3,2,NULL,'CHECKED_OUT','2026-12-31 05:36:55','2026-12-31 05:47:12'),(4,2,NULL,'ACTIVE','2026-12-31 05:47:44','2026-12-31 05:47:44');
/*!40000 ALTER TABLE `carts` ENABLE KEYS */;
UNLOCK TABLES;

--
-- Table structure for table `categories`
--

DROP TABLE IF EXISTS `categories`;
/*!40101 SET @saved_cs_client     = @@character_set_client */;
/*!50503 SET character_set_client = utf8mb4 */;
CREATE TABLE `categories` (
  `id` bigint unsigned NOT NULL AUTO_INCREMENT,
  `name` varchar(150) COLLATE utf8mb4_unicode_ci NOT NULL,
  `slug` varchar(255) COLLATE utf8mb4_unicode_ci NOT NULL,
  `description` text COLLATE utf8mb4_unicode_ci,
  `icon` text COLLATE utf8mb4_unicode_ci,
  `color` varchar(255) COLLATE utf8mb4_unicode_ci DEFAULT NULL,
  `is_active` tinyint(1) NOT NULL DEFAULT '1',
  `sort_order` int NOT NULL DEFAULT '0',
  `parent_id` bigint unsigned DEFAULT NULL,
  `created_at` timestamp NOT NULL DEFAULT CURRENT_TIMESTAMP,
  `updated_at` timestamp NULL DEFAULT NULL,
  PRIMARY KEY (`id`),
  UNIQUE KEY `categories_name_unique` (`name`),
  UNIQUE KEY `categories_slug_unique` (`slug`),
  KEY `categories_parent_id_foreign` (`parent_id`),
  CONSTRAINT `categories_parent_id_foreign` FOREIGN KEY (`parent_id`) REFERENCES `categories` (`id`) ON DELETE SET NULL
) ENGINE=InnoDB AUTO_INCREMENT=10 DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;
/*!40101 SET character_set_client = @saved_cs_client */;

--
-- Dumping data for table `categories`
--

LOCK TABLES `categories` WRITE;
/*!40000 ALTER TABLE `categories` DISABLE KEYS */;
INSERT INTO `categories` VALUES (1,'Electronics','electronics','Electronic devices and gadgets','M2 7h20M2 7v13a2 2 0 002 2h16a2 2 0 002-2V7M16 21V5a2 2 0 00-2-2h-4a2 2 0 00-2 2v16','from-purple-500 to-purple-600',1,1,NULL,'2026-12-30 06:07:45','2026-12-30 06:07:45'),(2,'Fashion','fashion','Clothing, accessories, and fashion items','M20.59 13.41L13.42 20.58a2 2 0 01-2.83 0L2 12V2h10l8.59 8.59a2 2 0 010 2.82zM7 7h.01','from-blue-500 to-blue-600',1,2,NULL,'2026-12-30 06:07:45','2026-12-30 06:07:45'),(3,'Home & Living','home-living','Home decor, furniture, and living essentials','M3 9l9-7 9 7v11a2 2 0 01-2 2H5a2 2 0 01-2-2V9zM9 22V12h6v10','from-green-500 to-green-600',1,3,NULL,'2026-12-30 06:07:45','2026-12-30 06:07:45'),(4,'Sports & Outdoors','sports-outdoors','Sports equipment and outdoor gear','M5 20h14l-7-14-7 14zM7 16l5-8 5 8M9 14h6','from-orange-500 to-orange-600',1,4,NULL,'2026-12-30 06:07:45','2026-12-30 06:07:45'),(5,'Beauty & Health','beauty-health','Beauty products and health essentials','M20.84 4.61a5.5 5.5 0 00-7.78 0L12 5.67l-1.06-1.06a5.5 5.5 0 00-7.78 7.78l1.06 1.06L12 21.23l7.78-7.78 1.06-1.06a5.5 5.5 0 000-7.78z','from-pink-500 to-pink-600',1,5,NULL,'2026-12-30 06:07:46','2026-12-30 06:07:46'),(6,'Books & Media','books-media','Books, magazines, and media content','M2 7h20M2 7v15h20V7M16 21V5a2 2 0 00-2-2h-4a2 2 0 00-2 2v16M6 11h12M6 15h12','from-teal-500 to-teal-600',1,6,NULL,'2026-12-30 06:07:46','2026-12-30 06:07:46'),(7,'Kitchen & Dining','kitchen-dining','Cookware, appliances, and modern dining essentials.','M12 6v6m0 0v6m0-6h6m-6 0H6','from-amber-500 to-orange-600',1,7,NULL,'2026-12-30 09:47:59','2026-12-30 09:47:59'),(8,'Toys & Games','toys-games','Board games, puzzles, and fun toys for all ages.','M14.752 11.168l-3.197-2.132A1 1 0 0010 9.87v4.263a1 1 0 001.555.832l3.197-2.132a1 1 0 000-1.664z','from-violet-500 to-purple-600',1,8,NULL,'2026-12-30 09:47:59','2026-12-30 09:47:59'),(9,'Office & Stationery','office-stationery','Ergonomic desk gear, notebooks, and productivity tools.','M9 12h6m-6 4h6m2 5H7a2 2 0 01-2-2V5a2 2 0 012-2h5.586a1 1 0 01.707.293l5.414 5.414a1 1 0 01.293.707V19a2 2 0 01-2 2z','from-slate-600 to-zinc-800',1,9,NULL,'2026-12-30 09:47:59','2026-12-30 09:47:59');
/*!40000 ALTER TABLE `categories` ENABLE KEYS */;
UNLOCK TABLES;

--
-- Table structure for table `coupons`
--

DROP TABLE IF EXISTS `coupons`;
/*!40101 SET @saved_cs_client     = @@character_set_client */;
/*!50503 SET character_set_client = utf8mb4 */;
CREATE TABLE `coupons` (
  `id` bigint unsigned NOT NULL AUTO_INCREMENT,
  `code` varchar(255) COLLATE utf8mb4_unicode_ci NOT NULL,
  `discount_percent` decimal(5,2) NOT NULL,
  `min_order_amount` decimal(10,2) NOT NULL DEFAULT '0.00',
  `starts_at` timestamp NULL DEFAULT NULL,
  `ends_at` timestamp NULL DEFAULT NULL,
  `is_active` tinyint(1) NOT NULL DEFAULT '1',
  `usage_limit` int unsigned DEFAULT NULL,
  `used_count` int unsigned NOT NULL DEFAULT '0',
  `created_by` bigint unsigned DEFAULT NULL,
  `created_at` timestamp NULL DEFAULT NULL,
  `updated_at` timestamp NULL DEFAULT NULL,
  PRIMARY KEY (`id`),
  UNIQUE KEY `coupons_code_unique` (`code`),
  KEY `coupons_created_by_foreign` (`created_by`),
  KEY `coupons_is_active_starts_at_ends_at_index` (`is_active`,`starts_at`,`ends_at`),
  CONSTRAINT `coupons_created_by_foreign` FOREIGN KEY (`created_by`) REFERENCES `users` (`id`) ON DELETE SET NULL
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;
/*!40101 SET character_set_client = @saved_cs_client */;

--
-- Dumping data for table `coupons`
--

LOCK TABLES `coupons` WRITE;
/*!40000 ALTER TABLE `coupons` DISABLE KEYS */;
/*!40000 ALTER TABLE `coupons` ENABLE KEYS */;
UNLOCK TABLES;

--
-- Table structure for table `customer_notifications`
--

DROP TABLE IF EXISTS `customer_notifications`;
/*!40101 SET @saved_cs_client     = @@character_set_client */;
/*!50503 SET character_set_client = utf8mb4 */;
CREATE TABLE `customer_notifications` (
  `id` bigint unsigned NOT NULL AUTO_INCREMENT,
  `user_id` bigint unsigned NOT NULL,
  `order_id` bigint unsigned DEFAULT NULL,
  `type` varchar(50) COLLATE utf8mb4_unicode_ci NOT NULL,
  `title` varchar(150) COLLATE utf8mb4_unicode_ci NOT NULL,
  `message` text COLLATE utf8mb4_unicode_ci NOT NULL,
  `is_read` tinyint(1) NOT NULL DEFAULT '0',
  `read_at` timestamp NULL DEFAULT NULL,
  `created_at` timestamp NULL DEFAULT NULL,
  `updated_at` timestamp NULL DEFAULT NULL,
  PRIMARY KEY (`id`),
  KEY `customer_notifications_order_id_foreign` (`order_id`),
  KEY `idx_customer_notifications_user_read_created` (`user_id`,`is_read`,`created_at`),
  KEY `idx_customer_notifications_user_created` (`user_id`,`created_at`),
  CONSTRAINT `customer_notifications_order_id_foreign` FOREIGN KEY (`order_id`) REFERENCES `orders` (`id`) ON DELETE SET NULL,
  CONSTRAINT `customer_notifications_user_id_foreign` FOREIGN KEY (`user_id`) REFERENCES `users` (`id`) ON DELETE CASCADE
) ENGINE=InnoDB AUTO_INCREMENT=4 DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;
/*!40101 SET character_set_client = @saved_cs_client */;

--
-- Dumping data for table `customer_notifications`
--

LOCK TABLES `customer_notifications` WRITE;
/*!40000 ALTER TABLE `customer_notifications` DISABLE KEYS */;
INSERT INTO `customer_notifications` VALUES (1,2,1,'ORDER_SHIPPED','Order shipped','Your order #ORD-00001 has been shipped.',1,'2026-12-31 05:44:14','2026-12-31 05:43:44','2026-12-31 05:44:14'),(2,2,1,'ORDER_DELIVERED','Order delivered','Your order #ORD-00001 has been delivered.',1,'2026-12-31 05:44:44','2026-12-31 05:44:28','2026-12-31 05:44:44'),(3,2,2,'ORDER_DELIVERED','Order delivered','Your order #ORD-00002 has been delivered.',1,'2026-12-31 05:47:39','2026-12-31 05:47:30','2026-12-31 05:47:39');
/*!40000 ALTER TABLE `customer_notifications` ENABLE KEYS */;
UNLOCK TABLES;

--
-- Table structure for table `failed_jobs`
--

DROP TABLE IF EXISTS `failed_jobs`;
/*!40101 SET @saved_cs_client     = @@character_set_client */;
/*!50503 SET character_set_client = utf8mb4 */;
CREATE TABLE `failed_jobs` (
  `id` bigint unsigned NOT NULL AUTO_INCREMENT,
  `uuid` varchar(255) COLLATE utf8mb4_unicode_ci NOT NULL,
  `connection` text COLLATE utf8mb4_unicode_ci NOT NULL,
  `queue` text COLLATE utf8mb4_unicode_ci NOT NULL,
  `payload` longtext COLLATE utf8mb4_unicode_ci NOT NULL,
  `exception` longtext COLLATE utf8mb4_unicode_ci NOT NULL,
  `failed_at` timestamp NOT NULL DEFAULT CURRENT_TIMESTAMP,
  PRIMARY KEY (`id`),
  UNIQUE KEY `failed_jobs_uuid_unique` (`uuid`)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;
/*!40101 SET character_set_client = @saved_cs_client */;

--
-- Dumping data for table `failed_jobs`
--

LOCK TABLES `failed_jobs` WRITE;
/*!40000 ALTER TABLE `failed_jobs` DISABLE KEYS */;
/*!40000 ALTER TABLE `failed_jobs` ENABLE KEYS */;
UNLOCK TABLES;

--
-- Table structure for table `jobs`
--

DROP TABLE IF EXISTS `jobs`;
/*!40101 SET @saved_cs_client     = @@character_set_client */;
/*!50503 SET character_set_client = utf8mb4 */;
CREATE TABLE `jobs` (
  `id` bigint unsigned NOT NULL AUTO_INCREMENT,
  `queue` varchar(255) COLLATE utf8mb4_unicode_ci NOT NULL,
  `payload` longtext COLLATE utf8mb4_unicode_ci NOT NULL,
  `attempts` tinyint unsigned NOT NULL,
  `reserved_at` int unsigned DEFAULT NULL,
  `available_at` int unsigned NOT NULL,
  `created_at` int unsigned NOT NULL,
  PRIMARY KEY (`id`),
  KEY `jobs_queue_index` (`queue`)
) ENGINE=InnoDB AUTO_INCREMENT=4 DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;
/*!40101 SET character_set_client = @saved_cs_client */;

--
-- Dumping data for table `jobs`
--

LOCK TABLES `jobs` WRITE;
/*!40000 ALTER TABLE `jobs` DISABLE KEYS */;
INSERT INTO `jobs` VALUES (1,'default','{\"uuid\":\"28d91369-f9ed-4642-b1b0-faceeb86cffa\",\"displayName\":\"App\\\\Mail\\\\OrderShipped\",\"job\":\"Illuminate\\\\Queue\\\\CallQueuedHandler@call\",\"maxTries\":null,\"maxExceptions\":null,\"failOnTimeout\":false,\"backoff\":null,\"timeout\":null,\"retryUntil\":null,\"data\":{\"commandName\":\"Illuminate\\\\Mail\\\\SendQueuedMailable\",\"command\":\"O:34:\\\"Illuminate\\\\Mail\\\\SendQueuedMailable\\\":17:{s:8:\\\"mailable\\\";O:21:\\\"App\\\\Mail\\\\OrderShipped\\\":4:{s:5:\\\"order\\\";O:45:\\\"Illuminate\\\\Contracts\\\\Database\\\\ModelIdentifier\\\":5:{s:5:\\\"class\\\";s:16:\\\"App\\\\Models\\\\Order\\\";s:2:\\\"id\\\";i:1;s:9:\\\"relations\\\";a:3:{i:0;s:5:\\\"items\\\";i:1;s:13:\\\"items.product\\\";i:2;s:4:\\\"user\\\";}s:10:\\\"connection\\\";s:5:\\\"mysql\\\";s:15:\\\"collectionClass\\\";N;}s:10:\\\"orderLabel\\\";s:10:\\\"#ORD-00001\\\";s:2:\\\"to\\\";a:1:{i:0;a:2:{s:4:\\\"name\\\";N;s:7:\\\"address\\\";s:22:\\\"munnakarim65@gmail.com\\\";}}s:6:\\\"mailer\\\";s:4:\\\"smtp\\\";}s:5:\\\"tries\\\";N;s:7:\\\"timeout\\\";N;s:13:\\\"maxExceptions\\\";N;s:17:\\\"shouldBeEncrypted\\\";b:0;s:10:\\\"connection\\\";N;s:5:\\\"queue\\\";N;s:12:\\\"messageGroup\\\";N;s:12:\\\"deduplicator\\\";N;s:5:\\\"delay\\\";N;s:11:\\\"afterCommit\\\";N;s:10:\\\"middleware\\\";a:0:{}s:7:\\\"chained\\\";a:0:{}s:15:\\\"chainConnection\\\";N;s:10:\\\"chainQueue\\\";N;s:19:\\\"chainCatchCallbacks\\\";N;s:3:\\\"job\\\";N;}\"},\"createdAt\":1798695824,\"delay\":null}',0,NULL,1798695824,1798695824),(2,'default','{\"uuid\":\"562b509e-9b33-47df-9c7c-1c6a206779e0\",\"displayName\":\"App\\\\Mail\\\\OrderDelivered\",\"job\":\"Illuminate\\\\Queue\\\\CallQueuedHandler@call\",\"maxTries\":null,\"maxExceptions\":null,\"failOnTimeout\":false,\"backoff\":null,\"timeout\":null,\"retryUntil\":null,\"data\":{\"commandName\":\"Illuminate\\\\Mail\\\\SendQueuedMailable\",\"command\":\"O:34:\\\"Illuminate\\\\Mail\\\\SendQueuedMailable\\\":17:{s:8:\\\"mailable\\\";O:23:\\\"App\\\\Mail\\\\OrderDelivered\\\":4:{s:5:\\\"order\\\";O:45:\\\"Illuminate\\\\Contracts\\\\Database\\\\ModelIdentifier\\\":5:{s:5:\\\"class\\\";s:16:\\\"App\\\\Models\\\\Order\\\";s:2:\\\"id\\\";i:1;s:9:\\\"relations\\\";a:3:{i:0;s:5:\\\"items\\\";i:1;s:13:\\\"items.product\\\";i:2;s:4:\\\"user\\\";}s:10:\\\"connection\\\";s:5:\\\"mysql\\\";s:15:\\\"collectionClass\\\";N;}s:10:\\\"orderLabel\\\";s:10:\\\"#ORD-00001\\\";s:2:\\\"to\\\";a:1:{i:0;a:2:{s:4:\\\"name\\\";N;s:7:\\\"address\\\";s:22:\\\"munnakarim65@gmail.com\\\";}}s:6:\\\"mailer\\\";s:4:\\\"smtp\\\";}s:5:\\\"tries\\\";N;s:7:\\\"timeout\\\";N;s:13:\\\"maxExceptions\\\";N;s:17:\\\"shouldBeEncrypted\\\";b:0;s:10:\\\"connection\\\";N;s:5:\\\"queue\\\";N;s:12:\\\"messageGroup\\\";N;s:12:\\\"deduplicator\\\";N;s:5:\\\"delay\\\";N;s:11:\\\"afterCommit\\\";N;s:10:\\\"middleware\\\";a:0:{}s:7:\\\"chained\\\";a:0:{}s:15:\\\"chainConnection\\\";N;s:10:\\\"chainQueue\\\";N;s:19:\\\"chainCatchCallbacks\\\";N;s:3:\\\"job\\\";N;}\"},\"createdAt\":1798695868,\"delay\":null}',0,NULL,1798695868,1798695868),(3,'default','{\"uuid\":\"393da11b-e102-4c0f-bc5f-c0ddce6d7675\",\"displayName\":\"App\\\\Mail\\\\OrderDelivered\",\"job\":\"Illuminate\\\\Queue\\\\CallQueuedHandler@call\",\"maxTries\":null,\"maxExceptions\":null,\"failOnTimeout\":false,\"backoff\":null,\"timeout\":null,\"retryUntil\":null,\"data\":{\"commandName\":\"Illuminate\\\\Mail\\\\SendQueuedMailable\",\"command\":\"O:34:\\\"Illuminate\\\\Mail\\\\SendQueuedMailable\\\":17:{s:8:\\\"mailable\\\";O:23:\\\"App\\\\Mail\\\\OrderDelivered\\\":4:{s:5:\\\"order\\\";O:45:\\\"Illuminate\\\\Contracts\\\\Database\\\\ModelIdentifier\\\":5:{s:5:\\\"class\\\";s:16:\\\"App\\\\Models\\\\Order\\\";s:2:\\\"id\\\";i:2;s:9:\\\"relations\\\";a:3:{i:0;s:5:\\\"items\\\";i:1;s:13:\\\"items.product\\\";i:2;s:4:\\\"user\\\";}s:10:\\\"connection\\\";s:5:\\\"mysql\\\";s:15:\\\"collectionClass\\\";N;}s:10:\\\"orderLabel\\\";s:10:\\\"#ORD-00002\\\";s:2:\\\"to\\\";a:1:{i:0;a:2:{s:4:\\\"name\\\";N;s:7:\\\"address\\\";s:22:\\\"munnakarim65@gmail.com\\\";}}s:6:\\\"mailer\\\";s:4:\\\"smtp\\\";}s:5:\\\"tries\\\";N;s:7:\\\"timeout\\\";N;s:13:\\\"maxExceptions\\\";N;s:17:\\\"shouldBeEncrypted\\\";b:0;s:10:\\\"connection\\\";N;s:5:\\\"queue\\\";N;s:12:\\\"messageGroup\\\";N;s:12:\\\"deduplicator\\\";N;s:5:\\\"delay\\\";N;s:11:\\\"afterCommit\\\";N;s:10:\\\"middleware\\\";a:0:{}s:7:\\\"chained\\\";a:0:{}s:15:\\\"chainConnection\\\";N;s:10:\\\"chainQueue\\\";N;s:19:\\\"chainCatchCallbacks\\\";N;s:3:\\\"job\\\";N;}\"},\"createdAt\":1798696050,\"delay\":null}',0,NULL,1798696050,1798696050);
/*!40000 ALTER TABLE `jobs` ENABLE KEYS */;
UNLOCK TABLES;

--
-- Table structure for table `loyalty_points`
--

DROP TABLE IF EXISTS `loyalty_points`;
/*!40101 SET @saved_cs_client     = @@character_set_client */;
/*!50503 SET character_set_client = utf8mb4 */;
CREATE TABLE `loyalty_points` (
  `id` bigint unsigned NOT NULL AUTO_INCREMENT,
  `user_id` bigint unsigned NOT NULL,
  `points` int NOT NULL DEFAULT '0',
  `total_earned` decimal(10,2) NOT NULL DEFAULT '0.00',
  `total_redeemed` decimal(10,2) NOT NULL DEFAULT '0.00',
  `created_at` timestamp NULL DEFAULT NULL,
  `updated_at` timestamp NULL DEFAULT NULL,
  PRIMARY KEY (`id`),
  KEY `loyalty_points_user_id_index` (`user_id`),
  CONSTRAINT `loyalty_points_user_id_foreign` FOREIGN KEY (`user_id`) REFERENCES `users` (`id`) ON DELETE CASCADE
) ENGINE=InnoDB AUTO_INCREMENT=2 DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;
/*!40101 SET character_set_client = @saved_cs_client */;

--
-- Dumping data for table `loyalty_points`
--

LOCK TABLES `loyalty_points` WRITE;
/*!40000 ALTER TABLE `loyalty_points` DISABLE KEYS */;
INSERT INTO `loyalty_points` VALUES (1,2,1,1.00,0.00,'2026-12-31 05:44:28','2026-12-31 05:44:28');
/*!40000 ALTER TABLE `loyalty_points` ENABLE KEYS */;
UNLOCK TABLES;

--
-- Table structure for table `loyalty_transactions`
--

DROP TABLE IF EXISTS `loyalty_transactions`;
/*!40101 SET @saved_cs_client     = @@character_set_client */;
/*!50503 SET character_set_client = utf8mb4 */;
CREATE TABLE `loyalty_transactions` (
  `id` bigint unsigned NOT NULL AUTO_INCREMENT,
  `user_id` bigint unsigned NOT NULL,
  `order_id` bigint unsigned DEFAULT NULL,
  `type` enum('earned','redeemed','expired','adjusted') COLLATE utf8mb4_unicode_ci NOT NULL,
  `points` int NOT NULL,
  `order_amount` decimal(10,2) DEFAULT NULL,
  `description` text COLLATE utf8mb4_unicode_ci,
  `created_at` timestamp NULL DEFAULT NULL,
  `updated_at` timestamp NULL DEFAULT NULL,
  PRIMARY KEY (`id`),
  KEY `loyalty_transactions_user_id_index` (`user_id`),
  KEY `loyalty_transactions_order_id_index` (`order_id`),
  KEY `loyalty_transactions_type_index` (`type`),
  CONSTRAINT `loyalty_transactions_order_id_foreign` FOREIGN KEY (`order_id`) REFERENCES `orders` (`id`) ON DELETE SET NULL,
  CONSTRAINT `loyalty_transactions_user_id_foreign` FOREIGN KEY (`user_id`) REFERENCES `users` (`id`) ON DELETE CASCADE
) ENGINE=InnoDB AUTO_INCREMENT=3 DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;
/*!40101 SET character_set_client = @saved_cs_client */;

--
-- Dumping data for table `loyalty_transactions`
--

LOCK TABLES `loyalty_transactions` WRITE;
/*!40000 ALTER TABLE `loyalty_transactions` DISABLE KEYS */;
INSERT INTO `loyalty_transactions` VALUES (1,2,1,'earned',1,39.99,'Earned 1 points from order #1','2026-12-31 05:44:28','2026-12-31 05:44:28'),(2,2,2,'earned',0,16.50,'Earned 0 points from order #2','2026-12-31 05:47:30','2026-12-31 05:47:30');
/*!40000 ALTER TABLE `loyalty_transactions` ENABLE KEYS */;
UNLOCK TABLES;

--
-- Table structure for table `migrations`
--

DROP TABLE IF EXISTS `migrations`;
/*!40101 SET @saved_cs_client     = @@character_set_client */;
/*!50503 SET character_set_client = utf8mb4 */;
CREATE TABLE `migrations` (
  `id` int unsigned NOT NULL AUTO_INCREMENT,
  `migration` varchar(255) COLLATE utf8mb4_unicode_ci NOT NULL,
  `batch` int NOT NULL,
  PRIMARY KEY (`id`)
) ENGINE=InnoDB AUTO_INCREMENT=46 DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;
/*!40101 SET character_set_client = @saved_cs_client */;

--
-- Dumping data for table `migrations`
--

LOCK TABLES `migrations` WRITE;
/*!40000 ALTER TABLE `migrations` DISABLE KEYS */;
INSERT INTO `migrations` VALUES (1,'2025_12_17_065322_create_personal_access_tokens_table',1),(2,'2025_12_17_083947_create_sessions_table',1),(3,'2025_12_17_091201_create_users_table',1),(4,'2025_12_17_091202_create_roles_table',1),(5,'2025_12_17_091203_create_permissions_table',1),(6,'2025_12_17_091204_create_user_roles_table',1),(7,'2025_12_17_091205_create_role_permissions_table',1),(8,'2025_12_17_091206_create_otp_codes_table',1),(9,'2025_12_17_091207_create_categories_table',1),(10,'2025_12_17_091208_create_products_table',1),(11,'2025_12_17_091209_create_product_images_table',1),(12,'2025_12_17_091210_create_price_history_table',1),(13,'2025_12_17_091211_create_carts_table',1),(14,'2025_12_17_091212_create_cart_items_table',1),(15,'2025_12_17_091213_create_orders_table',1),(16,'2025_12_17_091214_create_order_items_table',1),(17,'2025_12_17_091215_create_shipments_table',1),(18,'2025_12_17_091216_create_shipment_events_table',1),(19,'2025_12_17_091217_create_translations_table',1),(20,'2025_12_17_091218_create_audit_log_table',1),(21,'2025_12_17_091219_create_pending_users_table',1),(22,'2025_12_17_091220_add_pending_user_id_to_otp_codes_table',1),(23,'2025_12_17_091221_increase_otp_code_length',1),(24,'2025_12_17_091222_add_reset_token_purpose',1),(25,'2025_12_19_105638_add_fields_to_categories_table',1),(26,'2025_12_22_063744_create_user_addresses_table',1),(27,'2025_12_22_071639_add_avatar_to_users_table',1),(28,'2025_12_22_092317_add_profile_fields_to_users_table',1),(29,'2026_01_05_000001_add_product_details_to_products_table',1),(30,'2026_01_05_000002_backfill_product_detail_fields',1),(31,'2026_01_05_000003_create_reviews_table',1),(32,'2026_01_05_000004_add_product_discounts_to_products_table',1),(33,'2026_01_05_000005_add_discount_fields_to_order_items_table',1),(34,'2026_01_07_000002_create_customer_notifications_table',1),(35,'2026_01_07_113729_create_jobs_table',1),(36,'2026_01_10_000001_add_payment_fields_to_orders_table',1),(37,'2026_01_13_000001_sync_cod_payment_status_for_delivery',1),(38,'2026_01_13_000002_update_orders_user_fk_cascade',1),(39,'2026_01_13_100340_create_failed_jobs_table',1),(40,'2026_01_13_194936_add_indexes_to_products_table',1),(41,'2026_01_14_000001_add_customer_notifications_user_created_index',1),(42,'2026_01_14_130146_create_loyalty_points_table',1),(43,'2026_01_14_130236_add_loyalty_points_to_orders_table',1),(44,'2026_01_15_000001_create_coupons_table',1),(45,'2026_01_15_000002_add_coupon_fields_to_orders_table',1);
/*!40000 ALTER TABLE `migrations` ENABLE KEYS */;
UNLOCK TABLES;

--
-- Table structure for table `order_items`
--

DROP TABLE IF EXISTS `order_items`;
/*!40101 SET @saved_cs_client     = @@character_set_client */;
/*!50503 SET character_set_client = utf8mb4 */;
CREATE TABLE `order_items` (
  `id` bigint unsigned NOT NULL AUTO_INCREMENT,
  `order_id` bigint unsigned NOT NULL,
  `product_id` bigint unsigned NOT NULL,
  `quantity` int NOT NULL,
  `unit_price` decimal(18,2) NOT NULL,
  `original_unit_price` decimal(18,2) DEFAULT NULL,
  `discount_percent` decimal(5,2) NOT NULL DEFAULT '0.00',
  `total_price` decimal(18,2) NOT NULL,
  `created_at` timestamp NOT NULL DEFAULT CURRENT_TIMESTAMP,
  PRIMARY KEY (`id`),
  KEY `order_items_product_id_foreign` (`product_id`),
  KEY `idx_order_items_order` (`order_id`),
  CONSTRAINT `order_items_order_id_foreign` FOREIGN KEY (`order_id`) REFERENCES `orders` (`id`) ON DELETE CASCADE,
  CONSTRAINT `order_items_product_id_foreign` FOREIGN KEY (`product_id`) REFERENCES `products` (`id`) ON DELETE RESTRICT
) ENGINE=InnoDB AUTO_INCREMENT=3 DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;
/*!40101 SET character_set_client = @saved_cs_client */;

--
-- Dumping data for table `order_items`
--

LOCK TABLES `order_items` WRITE;
/*!40000 ALTER TABLE `order_items` DISABLE KEYS */;
INSERT INTO `order_items` VALUES (1,1,126,1,39.99,39.99,0.00,39.99,'2026-12-31 05:36:44'),(2,2,124,1,16.50,16.50,0.00,16.50,'2026-12-31 05:47:12');
/*!40000 ALTER TABLE `order_items` ENABLE KEYS */;
UNLOCK TABLES;

--
-- Table structure for table `orders`
--

DROP TABLE IF EXISTS `orders`;
/*!40101 SET @saved_cs_client     = @@character_set_client */;
/*!50503 SET character_set_client = utf8mb4 */;
CREATE TABLE `orders` (
  `id` bigint unsigned NOT NULL AUTO_INCREMENT,
  `user_id` bigint unsigned NOT NULL,
  `status` enum('PENDING','PAID','SHIPPED','DELIVERED','CANCELLED') COLLATE utf8mb4_unicode_ci NOT NULL DEFAULT 'PENDING',
  `payment_method` enum('COD','STRIPE') COLLATE utf8mb4_unicode_ci NOT NULL DEFAULT 'COD',
  `payment_status` enum('UNPAID','PENDING','PAID','FAILED') COLLATE utf8mb4_unicode_ci NOT NULL DEFAULT 'UNPAID',
  `stripe_payment_intent_id` varchar(255) COLLATE utf8mb4_unicode_ci DEFAULT NULL,
  `stripe_payment_status` varchar(255) COLLATE utf8mb4_unicode_ci DEFAULT NULL,
  `paid_at` timestamp NULL DEFAULT NULL,
  `total_amount` decimal(18,2) NOT NULL DEFAULT '0.00',
  `loyalty_points_used` int NOT NULL DEFAULT '0',
  `loyalty_points_earned` int NOT NULL DEFAULT '0',
  `discount_from_points` decimal(10,2) NOT NULL DEFAULT '0.00',
  `coupon_id` bigint unsigned DEFAULT NULL,
  `coupon_code` varchar(255) COLLATE utf8mb4_unicode_ci DEFAULT NULL,
  `coupon_discount_percent` decimal(5,2) NOT NULL DEFAULT '0.00',
  `coupon_discount_amount` decimal(10,2) NOT NULL DEFAULT '0.00',
  `currency` char(3) COLLATE utf8mb4_unicode_ci NOT NULL DEFAULT 'USD',
  `shipping_address` json DEFAULT NULL,
  `created_at` timestamp NULL DEFAULT NULL,
  `updated_at` timestamp NULL DEFAULT NULL,
  PRIMARY KEY (`id`),
  KEY `idx_orders_user_status` (`user_id`,`status`),
  KEY `idx_orders_payment` (`payment_method`,`payment_status`),
  KEY `orders_coupon_id_foreign` (`coupon_id`),
  CONSTRAINT `orders_coupon_id_foreign` FOREIGN KEY (`coupon_id`) REFERENCES `coupons` (`id`) ON DELETE SET NULL,
  CONSTRAINT `orders_user_id_foreign` FOREIGN KEY (`user_id`) REFERENCES `users` (`id`) ON DELETE CASCADE
) ENGINE=InnoDB AUTO_INCREMENT=3 DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;
/*!40101 SET character_set_client = @saved_cs_client */;

--
-- Dumping data for table `orders`
--

LOCK TABLES `orders` WRITE;
/*!40000 ALTER TABLE `orders` DISABLE KEYS */;
INSERT INTO `orders` VALUES (1,2,'DELIVERED','COD','PAID',NULL,NULL,'2026-12-31 05:44:28',39.99,0,1,0.00,NULL,NULL,0.00,0.00,'USD','{\"city\": \"ghdfgdrfg\", \"phone\": \"6666364\", \"country\": \"US\", \"full_name\": \"Munna\", \"postal_code\": \"54553\", \"address_line_1\": \"fgbxdxxgb\", \"address_line_2\": null, \"state_province\": \"fdgsdgsg\"}','2026-12-31 05:36:44','2026-12-31 05:44:28'),(2,2,'DELIVERED','COD','PAID',NULL,NULL,'2026-12-31 05:47:30',16.50,0,0,0.00,NULL,NULL,0.00,0.00,'USD','{\"city\": \"ghdfgdrfg\", \"phone\": \"6666364\", \"country\": \"US\", \"full_name\": \"Munna\", \"postal_code\": \"54553\", \"address_line_1\": \"fgbxdxxgb\", \"address_line_2\": null, \"state_province\": \"fdgsdgsg\"}','2026-12-31 05:47:12','2026-12-31 05:47:30');
/*!40000 ALTER TABLE `orders` ENABLE KEYS */;
UNLOCK TABLES;

--
-- Table structure for table `otp_codes`
--

DROP TABLE IF EXISTS `otp_codes`;
/*!40101 SET @saved_cs_client     = @@character_set_client */;
/*!50503 SET character_set_client = utf8mb4 */;
CREATE TABLE `otp_codes` (
  `id` bigint unsigned NOT NULL AUTO_INCREMENT,
  `user_id` bigint unsigned DEFAULT NULL,
  `pending_user_id` bigint unsigned DEFAULT NULL,
  `code` varchar(100) COLLATE utf8mb4_unicode_ci NOT NULL,
  `purpose` enum('LOGIN','PASSWORD_RESET','GENERAL','RESET_TOKEN') COLLATE utf8mb4_unicode_ci DEFAULT NULL,
  `expires_at` datetime NOT NULL,
  `used_at` datetime DEFAULT NULL,
  `created_at` timestamp NOT NULL DEFAULT CURRENT_TIMESTAMP,
  PRIMARY KEY (`id`),
  UNIQUE KEY `uk_active_otp` (`user_id`,`purpose`,`code`,`used_at`),
  KEY `idx_otp_lookup` (`user_id`,`purpose`,`expires_at`),
  KEY `otp_codes_pending_user_id_foreign` (`pending_user_id`),
  CONSTRAINT `otp_codes_pending_user_id_foreign` FOREIGN KEY (`pending_user_id`) REFERENCES `pending_users` (`id`) ON DELETE CASCADE,
  CONSTRAINT `otp_codes_user_id_foreign` FOREIGN KEY (`user_id`) REFERENCES `users` (`id`) ON DELETE CASCADE
) ENGINE=InnoDB AUTO_INCREMENT=6 DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;
/*!40101 SET character_set_client = @saved_cs_client */;

--
-- Dumping data for table `otp_codes`
--

LOCK TABLES `otp_codes` WRITE;
/*!40000 ALTER TABLE `otp_codes` DISABLE KEYS */;
/*!40000 ALTER TABLE `otp_codes` ENABLE KEYS */;
UNLOCK TABLES;

--
-- Table structure for table `pending_users`
--

DROP TABLE IF EXISTS `pending_users`;
/*!40101 SET @saved_cs_client     = @@character_set_client */;
/*!50503 SET character_set_client = utf8mb4 */;
CREATE TABLE `pending_users` (
  `id` bigint unsigned NOT NULL AUTO_INCREMENT,
  `full_name` varchar(255) COLLATE utf8mb4_unicode_ci NOT NULL,
  `email` varchar(255) COLLATE utf8mb4_unicode_ci NOT NULL,
  `password_hash` varchar(255) COLLATE utf8mb4_unicode_ci NOT NULL,
  `created_at` timestamp NOT NULL DEFAULT CURRENT_TIMESTAMP,
  `expires_at` timestamp NULL DEFAULT NULL,
  PRIMARY KEY (`id`),
  UNIQUE KEY `pending_users_email_unique` (`email`),
  KEY `pending_users_email_expires_at_index` (`email`,`expires_at`)
) ENGINE=InnoDB AUTO_INCREMENT=7 DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;
/*!40101 SET character_set_client = @saved_cs_client */;

--
-- Dumping data for table `pending_users`
--

LOCK TABLES `pending_users` WRITE;
/*!40000 ALTER TABLE `pending_users` DISABLE KEYS */;
/*!40000 ALTER TABLE `pending_users` ENABLE KEYS */;
UNLOCK TABLES;

--
-- Table structure for table `permissions`
--

DROP TABLE IF EXISTS `permissions`;
/*!40101 SET @saved_cs_client     = @@character_set_client */;
/*!50503 SET character_set_client = utf8mb4 */;
CREATE TABLE `permissions` (
  `id` bigint unsigned NOT NULL AUTO_INCREMENT,
  `name` varchar(64) COLLATE utf8mb4_unicode_ci NOT NULL,
  `description` varchar(255) COLLATE utf8mb4_unicode_ci DEFAULT NULL,
  PRIMARY KEY (`id`),
  UNIQUE KEY `permissions_name_unique` (`name`)
) ENGINE=InnoDB AUTO_INCREMENT=7 DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;
/*!40101 SET character_set_client = @saved_cs_client */;

--
-- Dumping data for table `permissions`
--

LOCK TABLES `permissions` WRITE;
/*!40000 ALTER TABLE `permissions` DISABLE KEYS */;
INSERT INTO `permissions` VALUES (1,'view_admin_dashboard','View Admin Dashboard'),(2,'manage_products','Manage Products'),(3,'manage_orders','Manage Orders'),(4,'manage_customers','Manage Customers'),(5,'shop_products','Shop Products'),(6,'view_profile','View Profile');
/*!40000 ALTER TABLE `permissions` ENABLE KEYS */;
UNLOCK TABLES;

--
-- Table structure for table `personal_access_tokens`
--

DROP TABLE IF EXISTS `personal_access_tokens`;
/*!40101 SET @saved_cs_client     = @@character_set_client */;
/*!50503 SET character_set_client = utf8mb4 */;
CREATE TABLE `personal_access_tokens` (
  `id` bigint unsigned NOT NULL AUTO_INCREMENT,
  `tokenable_type` varchar(255) COLLATE utf8mb4_unicode_ci NOT NULL,
  `tokenable_id` bigint unsigned NOT NULL,
  `name` text COLLATE utf8mb4_unicode_ci NOT NULL,
  `token` varchar(64) COLLATE utf8mb4_unicode_ci NOT NULL,
  `abilities` text COLLATE utf8mb4_unicode_ci,
  `last_used_at` timestamp NULL DEFAULT NULL,
  `expires_at` timestamp NULL DEFAULT NULL,
  `created_at` timestamp NULL DEFAULT NULL,
  `updated_at` timestamp NULL DEFAULT NULL,
  PRIMARY KEY (`id`),
  UNIQUE KEY `personal_access_tokens_token_unique` (`token`),
  KEY `personal_access_tokens_tokenable_type_tokenable_id_index` (`tokenable_type`,`tokenable_id`),
  KEY `personal_access_tokens_expires_at_index` (`expires_at`)
) ENGINE=InnoDB AUTO_INCREMENT=12 DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;
/*!40101 SET character_set_client = @saved_cs_client */;

--
-- Dumping data for table `personal_access_tokens`
--

LOCK TABLES `personal_access_tokens` WRITE;
/*!40000 ALTER TABLE `personal_access_tokens` DISABLE KEYS */;
INSERT INTO `personal_access_tokens` VALUES (1,'App\\Models\\User',1,'myapptoken','64bb29aa7177bf078f04b7a0fd863e3133c75cf1bcfa5c5b57868cb1531d730d','[\"*\"]','2026-12-30 06:36:44',NULL,'2026-12-30 06:10:10','2026-12-30 06:36:44'),(3,'App\\Models\\User',1,'myapptoken','e96f30a83c1d5cc95fd949283865aaef292c0f029dad1e27af9b6f37cef94d25','[\"*\"]','2026-12-31 04:55:48',NULL,'2026-12-30 08:35:48','2026-12-31 04:55:48'),(4,'App\\Models\\User',2,'myapptoken','f1174218eb1ff9d52a34beb760a8ee701c94f185b79949913bde7d866476cb7d','[\"*\"]',NULL,NULL,'2026-12-30 08:46:36','2026-12-30 08:46:36'),(6,'App\\Models\\User',2,'myapptoken','bbb12b2a39e05b4230d8e2c6aa43f16c5fc9bbf80cd2a03c6bc4ba70a0d02dd6','[\"*\"]','2026-12-30 10:01:41',NULL,'2026-12-30 10:00:40','2026-12-30 10:01:41'),(7,'App\\Models\\User',2,'myapptoken','eeafd4138db57af4cf5593f723a622168299b84c797d35ef82bacb588d87a2ae','[\"*\"]','2026-12-31 07:20:51',NULL,'2026-12-31 05:25:33','2026-12-31 07:20:51'),(9,'App\\Models\\User',3,'myapptoken','878114eab6d9458ee82d945dc5148c4ec7052bcfebd5da06bb530456bba14908','[\"*\"]','2026-12-31 05:33:35',NULL,'2026-12-31 05:33:06','2026-12-31 05:33:35'),(10,'App\\Models\\User',1,'myapptoken','eab49a808c6ca648a0c989407f903b8aaf75d2ad7f245286f4b8c4b83254ec1a','[\"*\"]','2026-12-31 05:53:09',NULL,'2026-12-31 05:42:28','2026-12-31 05:53:09'),(11,'App\\Models\\User',2,'myapptoken','3e7be1d3e8436a03ae5a1a13da801f5155fb9a6bec5e69b5548f39b7c16bd34e','[\"*\"]','2026-12-31 05:52:15',NULL,'2026-12-31 05:50:49','2026-12-31 05:52:15');
/*!40000 ALTER TABLE `personal_access_tokens` ENABLE KEYS */;
UNLOCK TABLES;

--
-- Table structure for table `price_history`
--

DROP TABLE IF EXISTS `price_history`;
/*!40101 SET @saved_cs_client     = @@character_set_client */;
/*!50503 SET character_set_client = utf8mb4 */;
CREATE TABLE `price_history` (
  `id` bigint unsigned NOT NULL AUTO_INCREMENT,
  `product_id` bigint unsigned NOT NULL,
  `old_price` decimal(18,2) NOT NULL,
  `new_price` decimal(18,2) NOT NULL,
  `currency` char(3) COLLATE utf8mb4_unicode_ci NOT NULL,
  `changed_by` bigint unsigned DEFAULT NULL,
  `changed_at` timestamp NOT NULL DEFAULT CURRENT_TIMESTAMP,
  PRIMARY KEY (`id`),
  KEY `price_history_changed_by_foreign` (`changed_by`),
  KEY `idx_ph_product` (`product_id`,`changed_at`),
  CONSTRAINT `price_history_changed_by_foreign` FOREIGN KEY (`changed_by`) REFERENCES `users` (`id`) ON DELETE SET NULL,
  CONSTRAINT `price_history_product_id_foreign` FOREIGN KEY (`product_id`) REFERENCES `products` (`id`) ON DELETE CASCADE
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;
/*!40101 SET character_set_client = @saved_cs_client */;

--
-- Dumping data for table `price_history`
--

LOCK TABLES `price_history` WRITE;
/*!40000 ALTER TABLE `price_history` DISABLE KEYS */;
/*!40000 ALTER TABLE `price_history` ENABLE KEYS */;
UNLOCK TABLES;

--
-- Table structure for table `product_images`
--

DROP TABLE IF EXISTS `product_images`;
/*!40101 SET @saved_cs_client     = @@character_set_client */;
/*!50503 SET character_set_client = utf8mb4 */;
CREATE TABLE `product_images` (
  `id` bigint unsigned NOT NULL AUTO_INCREMENT,
  `product_id` bigint unsigned NOT NULL,
  `url` varchar(500) COLLATE utf8mb4_unicode_ci NOT NULL,
  `alt_text` varchar(255) COLLATE utf8mb4_unicode_ci DEFAULT NULL,
  `is_primary` tinyint(1) NOT NULL DEFAULT '0',
  `created_at` timestamp NOT NULL DEFAULT CURRENT_TIMESTAMP,
  PRIMARY KEY (`id`),
  KEY `idx_product_images_product` (`product_id`),
  CONSTRAINT `product_images_product_id_foreign` FOREIGN KEY (`product_id`) REFERENCES `products` (`id`) ON DELETE CASCADE
) ENGINE=InnoDB AUTO_INCREMENT=315 DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;
/*!40101 SET character_set_client = @saved_cs_client */;

--
-- Dumping data for table `product_images`
--

LOCK TABLES `product_images` WRITE;
/*!40000 ALTER TABLE `product_images` DISABLE KEYS */;
INSERT INTO `product_images` VALUES (158,1,'http://localhost:8001/storage/products/elc-001.webp','Apple MacBook Pro 14 Inch Space Grey',1,'2026-12-30 06:32:41'),(159,1,'https://cdn.dummyjson.com/product-images/laptops/apple-macbook-pro-14-inch-space-grey/2.webp','Apple MacBook Pro 14 Inch Space Grey',0,'2026-12-30 06:32:41'),(160,1,'https://cdn.dummyjson.com/product-images/laptops/apple-macbook-pro-14-inch-space-grey/3.webp','Apple MacBook Pro 14 Inch Space Grey',0,'2026-12-30 06:32:41'),(161,2,'http://localhost:8001/storage/products/elc-002.webp','Asus Zenbook Pro Dual Screen Laptop',1,'2026-12-30 06:32:41'),(162,2,'https://cdn.dummyjson.com/product-images/laptops/asus-zenbook-pro-dual-screen-laptop/2.webp','Asus Zenbook Pro Dual Screen Laptop',0,'2026-12-30 06:32:41'),(163,2,'https://cdn.dummyjson.com/product-images/laptops/asus-zenbook-pro-dual-screen-laptop/3.webp','Asus Zenbook Pro Dual Screen Laptop',0,'2026-12-30 06:32:41'),(164,3,'http://localhost:8001/storage/products/elc-003.webp','Huawei Matebook X Pro',1,'2026-12-30 06:32:41'),(165,3,'https://cdn.dummyjson.com/product-images/laptops/huawei-matebook-x-pro/2.webp','Huawei Matebook X Pro',0,'2026-12-30 06:32:41'),(166,3,'https://cdn.dummyjson.com/product-images/laptops/huawei-matebook-x-pro/3.webp','Huawei Matebook X Pro',0,'2026-12-30 06:32:41'),(167,4,'http://localhost:8001/storage/products/elc-004.webp','iPad Mini 2021 Starlight',1,'2026-12-30 06:32:41'),(168,4,'https://cdn.dummyjson.com/product-images/tablets/ipad-mini-2021-starlight/2.webp','iPad Mini 2021 Starlight',0,'2026-12-30 06:32:41'),(169,4,'https://cdn.dummyjson.com/product-images/tablets/ipad-mini-2021-starlight/3.webp','iPad Mini 2021 Starlight',0,'2026-12-30 06:32:41'),(170,4,'https://cdn.dummyjson.com/product-images/tablets/ipad-mini-2021-starlight/4.webp','iPad Mini 2021 Starlight',0,'2026-12-30 06:32:41'),(171,5,'http://localhost:8001/storage/products/elc-005.webp','Samsung Galaxy Tab S8 Plus Grey',1,'2026-12-30 06:32:41'),(172,5,'https://cdn.dummyjson.com/product-images/tablets/samsung-galaxy-tab-s8-plus-grey/2.webp','Samsung Galaxy Tab S8 Plus Grey',0,'2026-12-30 06:32:41'),(173,5,'https://cdn.dummyjson.com/product-images/tablets/samsung-galaxy-tab-s8-plus-grey/3.webp','Samsung Galaxy Tab S8 Plus Grey',0,'2026-12-30 06:32:41'),(174,5,'https://cdn.dummyjson.com/product-images/tablets/samsung-galaxy-tab-s8-plus-grey/4.webp','Samsung Galaxy Tab S8 Plus Grey',0,'2026-12-30 06:32:42'),(175,6,'http://localhost:8001/storage/products/elc-006.webp','iPhone 5s',1,'2026-12-30 06:32:42'),(176,6,'https://cdn.dummyjson.com/product-images/smartphones/iphone-5s/2.webp','iPhone 5s',0,'2026-12-30 06:32:42'),(177,6,'https://cdn.dummyjson.com/product-images/smartphones/iphone-5s/3.webp','iPhone 5s',0,'2026-12-30 06:32:42'),(178,7,'http://localhost:8001/storage/products/elc-007.webp','iPhone 6',1,'2026-12-30 06:32:42'),(179,7,'https://cdn.dummyjson.com/product-images/smartphones/iphone-6/2.webp','iPhone 6',0,'2026-12-30 06:32:42'),(180,7,'https://cdn.dummyjson.com/product-images/smartphones/iphone-6/3.webp','iPhone 6',0,'2026-12-30 06:32:42'),(181,8,'http://localhost:8001/storage/products/elc-008.webp','iPhone 13 Pro',1,'2026-12-30 06:32:42'),(182,8,'https://cdn.dummyjson.com/product-images/smartphones/iphone-13-pro/2.webp','iPhone 13 Pro',0,'2026-12-30 06:32:42'),(183,8,'https://cdn.dummyjson.com/product-images/smartphones/iphone-13-pro/3.webp','iPhone 13 Pro',0,'2026-12-30 06:32:42'),(184,9,'http://localhost:8001/storage/products/elc-009.webp','Amazon Echo Plus',1,'2026-12-30 06:32:42'),(185,9,'https://cdn.dummyjson.com/product-images/mobile-accessories/amazon-echo-plus/2.webp','Amazon Echo Plus',0,'2026-12-30 06:32:42'),(186,10,'http://localhost:8001/storage/products/elc-010.webp','Apple Airpods',1,'2026-12-30 06:32:42'),(187,10,'https://cdn.dummyjson.com/product-images/mobile-accessories/apple-airpods/2.webp','Apple Airpods',0,'2026-12-30 06:32:42'),(188,10,'https://cdn.dummyjson.com/product-images/mobile-accessories/apple-airpods/3.webp','Apple Airpods',0,'2026-12-30 06:32:42'),(189,11,'http://localhost:8001/storage/products/elc-011.webp','Apple AirPods Max Silver',1,'2026-12-30 06:32:42'),(190,12,'http://localhost:8001/storage/products/elc-012.webp','Apple Airpower Wireless Charger',1,'2026-12-30 06:32:42'),(191,13,'http://localhost:8001/storage/products/fsh-001.webp','Blue & Black Check Shirt',1,'2026-12-30 06:32:42'),(192,13,'https://cdn.dummyjson.com/product-images/mens-shirts/blue-&-black-check-shirt/2.webp','Blue & Black Check Shirt',0,'2026-12-30 06:32:42'),(193,13,'https://cdn.dummyjson.com/product-images/mens-shirts/blue-&-black-check-shirt/3.webp','Blue & Black Check Shirt',0,'2026-12-30 06:32:42'),(194,13,'https://cdn.dummyjson.com/product-images/mens-shirts/blue-&-black-check-shirt/4.webp','Blue & Black Check Shirt',0,'2026-12-30 06:32:42'),(195,14,'http://localhost:8001/storage/products/fsh-002.webp','Gigabyte Aorus Men Tshirt',1,'2026-12-30 06:32:42'),(196,14,'https://cdn.dummyjson.com/product-images/mens-shirts/gigabyte-aorus-men-tshirt/2.webp','Gigabyte Aorus Men Tshirt',0,'2026-12-30 06:32:42'),(197,14,'https://cdn.dummyjson.com/product-images/mens-shirts/gigabyte-aorus-men-tshirt/3.webp','Gigabyte Aorus Men Tshirt',0,'2026-12-30 06:32:42'),(198,14,'https://cdn.dummyjson.com/product-images/mens-shirts/gigabyte-aorus-men-tshirt/4.webp','Gigabyte Aorus Men Tshirt',0,'2026-12-30 06:32:42'),(199,15,'http://localhost:8001/storage/products/fsh-003.webp','Nike Air Jordan 1 Red And Black',1,'2026-12-30 06:32:42'),(200,15,'https://cdn.dummyjson.com/product-images/mens-shoes/nike-air-jordan-1-red-and-black/2.webp','Nike Air Jordan 1 Red And Black',0,'2026-12-30 06:32:42'),(201,15,'https://cdn.dummyjson.com/product-images/mens-shoes/nike-air-jordan-1-red-and-black/3.webp','Nike Air Jordan 1 Red And Black',0,'2026-12-30 06:32:42'),(202,15,'https://cdn.dummyjson.com/product-images/mens-shoes/nike-air-jordan-1-red-and-black/4.webp','Nike Air Jordan 1 Red And Black',0,'2026-12-30 06:32:42'),(203,16,'http://localhost:8001/storage/products/fsh-004.webp','Nike Baseball Cleats',1,'2026-12-30 06:32:42'),(204,16,'https://cdn.dummyjson.com/product-images/mens-shoes/nike-baseball-cleats/2.webp','Nike Baseball Cleats',0,'2026-12-30 06:32:42'),(205,16,'https://cdn.dummyjson.com/product-images/mens-shoes/nike-baseball-cleats/3.webp','Nike Baseball Cleats',0,'2026-12-30 06:32:42'),(206,16,'https://cdn.dummyjson.com/product-images/mens-shoes/nike-baseball-cleats/4.webp','Nike Baseball Cleats',0,'2026-12-30 06:32:42'),(207,17,'http://localhost:8001/storage/products/fsh-005.webp','Brown Leather Belt Watch',1,'2026-12-30 06:32:42'),(208,17,'https://cdn.dummyjson.com/product-images/mens-watches/brown-leather-belt-watch/2.webp','Brown Leather Belt Watch',0,'2026-12-30 06:32:42'),(209,17,'https://cdn.dummyjson.com/product-images/mens-watches/brown-leather-belt-watch/3.webp','Brown Leather Belt Watch',0,'2026-12-30 06:32:42'),(210,18,'http://localhost:8001/storage/products/fsh-006.webp','Longines Master Collection',1,'2026-12-30 06:32:42'),(211,18,'https://cdn.dummyjson.com/product-images/mens-watches/longines-master-collection/2.webp','Longines Master Collection',0,'2026-12-30 06:32:42'),(212,18,'https://cdn.dummyjson.com/product-images/mens-watches/longines-master-collection/3.webp','Longines Master Collection',0,'2026-12-30 06:32:42'),(213,19,'http://localhost:8001/storage/products/fsh-007.webp','Black Women\'s Gown',1,'2026-12-30 06:32:42'),(214,19,'https://cdn.dummyjson.com/product-images/womens-dresses/black-women\'s-gown/2.webp','Black Women\'s Gown',0,'2026-12-30 06:32:42'),(215,19,'https://cdn.dummyjson.com/product-images/womens-dresses/black-women\'s-gown/3.webp','Black Women\'s Gown',0,'2026-12-30 06:32:42'),(216,19,'https://cdn.dummyjson.com/product-images/womens-dresses/black-women\'s-gown/4.webp','Black Women\'s Gown',0,'2026-12-30 06:32:42'),(217,20,'http://localhost:8001/storage/products/fsh-008.webp','Corset Leather With Skirt',1,'2026-12-30 06:32:42'),(218,20,'https://cdn.dummyjson.com/product-images/womens-dresses/corset-leather-with-skirt/2.webp','Corset Leather With Skirt',0,'2026-12-30 06:32:42'),(219,20,'https://cdn.dummyjson.com/product-images/womens-dresses/corset-leather-with-skirt/3.webp','Corset Leather With Skirt',0,'2026-12-30 06:32:42'),(220,20,'https://cdn.dummyjson.com/product-images/womens-dresses/corset-leather-with-skirt/4.webp','Corset Leather With Skirt',0,'2026-12-30 06:32:42'),(221,21,'http://localhost:8001/storage/products/fsh-009.webp','Blue Women\'s Handbag',1,'2026-12-30 06:32:42'),(222,21,'https://cdn.dummyjson.com/product-images/womens-bags/blue-women\'s-handbag/2.webp','Blue Women\'s Handbag',0,'2026-12-30 06:32:42'),(223,21,'https://cdn.dummyjson.com/product-images/womens-bags/blue-women\'s-handbag/3.webp','Blue Women\'s Handbag',0,'2026-12-30 06:32:42'),(224,22,'http://localhost:8001/storage/products/fsh-010.webp','Heshe Women\'s Leather Bag',1,'2026-12-30 06:32:42'),(225,22,'https://cdn.dummyjson.com/product-images/womens-bags/heshe-women\'s-leather-bag/2.webp','Heshe Women\'s Leather Bag',0,'2026-12-30 06:32:42'),(226,22,'https://cdn.dummyjson.com/product-images/womens-bags/heshe-women\'s-leather-bag/3.webp','Heshe Women\'s Leather Bag',0,'2026-12-30 06:32:42'),(227,23,'http://localhost:8001/storage/products/fsh-011.webp','Black Sun Glasses',1,'2026-12-30 06:32:42'),(228,23,'https://cdn.dummyjson.com/product-images/sunglasses/black-sun-glasses/2.webp','Black Sun Glasses',0,'2026-12-30 06:32:42'),(229,23,'https://cdn.dummyjson.com/product-images/sunglasses/black-sun-glasses/3.webp','Black Sun Glasses',0,'2026-12-30 06:32:42'),(230,24,'http://localhost:8001/storage/products/fsh-012.webp','Black & Brown Slipper',1,'2026-12-30 06:32:42'),(231,24,'https://cdn.dummyjson.com/product-images/womens-shoes/black-&-brown-slipper/2.webp','Black & Brown Slipper',0,'2026-12-30 06:32:42'),(232,24,'https://cdn.dummyjson.com/product-images/womens-shoes/black-&-brown-slipper/3.webp','Black & Brown Slipper',0,'2026-12-30 06:32:42'),(233,24,'https://cdn.dummyjson.com/product-images/womens-shoes/black-&-brown-slipper/4.webp','Black & Brown Slipper',0,'2026-12-30 06:32:42'),(234,25,'http://localhost:8001/storage/products/hom-001.webp','Annibale Colombo Bed',1,'2026-12-30 06:32:42'),(235,25,'https://cdn.dummyjson.com/product-images/furniture/annibale-colombo-bed/2.webp','Annibale Colombo Bed',0,'2026-12-30 06:32:42'),(236,25,'https://cdn.dummyjson.com/product-images/furniture/annibale-colombo-bed/3.webp','Annibale Colombo Bed',0,'2026-12-30 06:32:42'),(237,26,'http://localhost:8001/storage/products/hom-002.webp','Annibale Colombo Sofa',1,'2026-12-30 06:32:42'),(238,26,'https://cdn.dummyjson.com/product-images/furniture/annibale-colombo-sofa/2.webp','Annibale Colombo Sofa',0,'2026-12-30 06:32:42'),(239,26,'https://cdn.dummyjson.com/product-images/furniture/annibale-colombo-sofa/3.webp','Annibale Colombo Sofa',0,'2026-12-30 06:32:42'),(240,27,'http://localhost:8001/storage/products/hom-003.webp','Bedside Table African Cherry',1,'2026-12-30 06:32:42'),(241,27,'https://cdn.dummyjson.com/product-images/furniture/bedside-table-african-cherry/2.webp','Bedside Table African Cherry',0,'2026-12-30 06:32:42'),(242,27,'https://cdn.dummyjson.com/product-images/furniture/bedside-table-african-cherry/3.webp','Bedside Table African Cherry',0,'2026-12-30 06:32:42'),(243,28,'http://localhost:8001/storage/products/hom-004.webp','Decoration Swing',1,'2026-12-30 06:32:42'),(244,28,'https://cdn.dummyjson.com/product-images/home-decoration/decoration-swing/2.webp','Decoration Swing',0,'2026-12-30 06:32:42'),(245,28,'https://cdn.dummyjson.com/product-images/home-decoration/decoration-swing/3.webp','Decoration Swing',0,'2026-12-30 06:32:42'),(246,29,'http://localhost:8001/storage/products/hom-005.webp','Family Tree Photo Frame',1,'2026-12-30 06:32:42'),(247,30,'http://localhost:8001/storage/products/hom-006.webp','House Showpiece Plant',1,'2026-12-30 06:32:42'),(248,30,'https://cdn.dummyjson.com/product-images/home-decoration/house-showpiece-plant/2.webp','House Showpiece Plant',0,'2026-12-30 06:32:42'),(249,30,'https://cdn.dummyjson.com/product-images/home-decoration/house-showpiece-plant/3.webp','House Showpiece Plant',0,'2026-12-30 06:32:42'),(250,31,'http://localhost:8001/storage/products/hom-007.webp','Bamboo Spatula',1,'2026-12-30 06:32:42'),(251,32,'http://localhost:8001/storage/products/hom-008.webp','Black Aluminium Cup',1,'2026-12-30 06:32:42'),(252,32,'https://cdn.dummyjson.com/product-images/kitchen-accessories/black-aluminium-cup/2.webp','Black Aluminium Cup',0,'2026-12-30 06:32:42'),(253,33,'http://localhost:8001/storage/products/hom-009.webp','Black Whisk',1,'2026-12-30 06:32:42'),(254,34,'http://localhost:8001/storage/products/hom-010.webp','Boxed Blender',1,'2026-12-30 06:32:42'),(255,34,'https://cdn.dummyjson.com/product-images/kitchen-accessories/boxed-blender/2.webp','Boxed Blender',0,'2026-12-30 06:32:42'),(256,34,'https://cdn.dummyjson.com/product-images/kitchen-accessories/boxed-blender/3.webp','Boxed Blender',0,'2026-12-30 06:32:42'),(257,34,'https://cdn.dummyjson.com/product-images/kitchen-accessories/boxed-blender/4.webp','Boxed Blender',0,'2026-12-30 06:32:42'),(258,35,'http://localhost:8001/storage/products/hom-011.webp','Carbon Steel Wok',1,'2026-12-30 06:32:42'),(259,36,'http://localhost:8001/storage/products/hom-012.webp','Chopping Board',1,'2026-12-30 06:32:42'),(260,37,'http://localhost:8001/storage/products/spt-001.webp','American Football',1,'2026-12-30 06:32:42'),(261,38,'http://localhost:8001/storage/products/spt-002.webp','Baseball Ball',1,'2026-12-30 06:32:42'),(262,39,'http://localhost:8001/storage/products/spt-003.webp','Baseball Glove',1,'2026-12-30 06:32:42'),(263,39,'https://cdn.dummyjson.com/product-images/sports-accessories/baseball-glove/2.webp','Baseball Glove',0,'2026-12-30 06:32:42'),(264,39,'https://cdn.dummyjson.com/product-images/sports-accessories/baseball-glove/3.webp','Baseball Glove',0,'2026-12-30 06:32:42'),(265,40,'http://localhost:8001/storage/products/spt-004.webp','Basketball',1,'2026-12-30 06:32:42'),(266,41,'http://localhost:8001/storage/products/spt-005.webp','Basketball Rim',1,'2026-12-30 06:32:42'),(267,42,'http://localhost:8001/storage/products/spt-006.webp','Cricket Ball',1,'2026-12-30 06:32:42'),(268,43,'http://localhost:8001/storage/products/spt-007.webp','Cricket Bat',1,'2026-12-30 06:32:42'),(269,44,'http://localhost:8001/storage/products/spt-008.webp','Cricket Helmet',1,'2026-12-30 06:32:42'),(270,44,'https://cdn.dummyjson.com/product-images/sports-accessories/cricket-helmet/2.webp','Cricket Helmet',0,'2026-12-30 06:32:42'),(271,44,'https://cdn.dummyjson.com/product-images/sports-accessories/cricket-helmet/3.webp','Cricket Helmet',0,'2026-12-30 06:32:42'),(272,44,'https://cdn.dummyjson.com/product-images/sports-accessories/cricket-helmet/4.webp','Cricket Helmet',0,'2026-12-30 06:32:42'),(273,45,'http://localhost:8001/storage/products/spt-009.webp','Cricket Wicket',1,'2026-12-30 06:32:42'),(274,46,'http://localhost:8001/storage/products/spt-010.webp','Feather Shuttlecock',1,'2026-12-30 06:32:42'),(275,47,'http://localhost:8001/storage/products/spt-011.webp','Football',1,'2026-12-30 06:32:42'),(276,48,'http://localhost:8001/storage/products/spt-012.webp','Golf Ball',1,'2026-12-30 06:32:42'),(277,49,'http://localhost:8001/storage/products/bth-001.webp','Essence Mascara Lash Princess',1,'2026-12-30 06:32:42'),(278,50,'http://localhost:8001/storage/products/bth-002.webp','Eyeshadow Palette with Mirror',1,'2026-12-30 06:32:42'),(279,51,'http://localhost:8001/storage/products/bth-003.webp','Powder Canister',1,'2026-12-30 06:32:42'),(280,52,'http://localhost:8001/storage/products/bth-004.webp','Red Lipstick',1,'2026-12-30 06:32:42'),(281,53,'http://localhost:8001/storage/products/bth-005.webp','Red Nail Polish',1,'2026-12-30 06:32:42'),(282,54,'http://localhost:8001/storage/products/bth-006.webp','Calvin Klein CK One',1,'2026-12-30 06:32:42'),(283,54,'https://cdn.dummyjson.com/product-images/fragrances/calvin-klein-ck-one/2.webp','Calvin Klein CK One',0,'2026-12-30 06:32:42'),(284,54,'https://cdn.dummyjson.com/product-images/fragrances/calvin-klein-ck-one/3.webp','Calvin Klein CK One',0,'2026-12-30 06:32:42'),(285,55,'http://localhost:8001/storage/products/bth-007.webp','Chanel Coco Noir Eau De',1,'2026-12-30 06:32:42'),(286,55,'https://cdn.dummyjson.com/product-images/fragrances/chanel-coco-noir-eau-de/2.webp','Chanel Coco Noir Eau De',0,'2026-12-30 06:32:42'),(287,55,'https://cdn.dummyjson.com/product-images/fragrances/chanel-coco-noir-eau-de/3.webp','Chanel Coco Noir Eau De',0,'2026-12-30 06:32:42'),(288,56,'http://localhost:8001/storage/products/bth-008.webp','Dior J\'adore',1,'2026-12-30 06:32:42'),(289,56,'https://cdn.dummyjson.com/product-images/fragrances/dior-j\'adore/2.webp','Dior J\'adore',0,'2026-12-30 06:32:42'),(290,56,'https://cdn.dummyjson.com/product-images/fragrances/dior-j\'adore/3.webp','Dior J\'adore',0,'2026-12-30 06:32:42'),(291,57,'http://localhost:8001/storage/products/bth-009.webp','Dolce Shine Eau de',1,'2026-12-30 06:32:42'),(292,57,'https://cdn.dummyjson.com/product-images/fragrances/dolce-shine-eau-de/2.webp','Dolce Shine Eau de',0,'2026-12-30 06:32:42'),(293,57,'https://cdn.dummyjson.com/product-images/fragrances/dolce-shine-eau-de/3.webp','Dolce Shine Eau de',0,'2026-12-30 06:32:42'),(294,58,'http://localhost:8001/storage/products/bth-010.webp','Attitude Super Leaves Hand Soap',1,'2026-12-30 06:32:42'),(295,58,'https://cdn.dummyjson.com/product-images/skin-care/attitude-super-leaves-hand-soap/2.webp','Attitude Super Leaves Hand Soap',0,'2026-12-30 06:32:42'),(296,58,'https://cdn.dummyjson.com/product-images/skin-care/attitude-super-leaves-hand-soap/3.webp','Attitude Super Leaves Hand Soap',0,'2026-12-30 06:32:42'),(297,59,'http://localhost:8001/storage/products/bth-011.webp','Olay Ultra Moisture Shea Butter Body Wash',1,'2026-12-30 06:32:42'),(298,59,'https://cdn.dummyjson.com/product-images/skin-care/olay-ultra-moisture-shea-butter-body-wash/2.webp','Olay Ultra Moisture Shea Butter Body Wash',0,'2026-12-30 06:32:42'),(299,59,'https://cdn.dummyjson.com/product-images/skin-care/olay-ultra-moisture-shea-butter-body-wash/3.webp','Olay Ultra Moisture Shea Butter Body Wash',0,'2026-12-30 06:32:42'),(300,60,'http://localhost:8001/storage/products/bth-012.webp','Vaseline Men Body and Face Lotion',1,'2026-12-30 06:32:42'),(301,60,'https://cdn.dummyjson.com/product-images/skin-care/vaseline-men-body-and-face-lotion/2.webp','Vaseline Men Body and Face Lotion',0,'2026-12-30 06:32:42'),(302,60,'https://cdn.dummyjson.com/product-images/skin-care/vaseline-men-body-and-face-lotion/3.webp','Vaseline Men Body and Face Lotion',0,'2026-12-30 06:32:42'),(303,61,'http://localhost:8001/storage/products/bkm-001.jpg','Atomic Habits',1,'2026-12-30 06:32:42'),(304,62,'http://localhost:8001/storage/products/bkm-002.jpg','Deep Work',1,'2026-12-30 06:32:42'),(305,63,'http://localhost:8001/storage/products/bkm-003.jpg','The Design of Everyday Things',1,'2026-12-30 06:32:42'),(306,64,'http://localhost:8001/storage/products/bkm-004.jpg','Designing Data-Intensive Applications',1,'2026-12-30 06:32:42'),(307,65,'http://localhost:8001/storage/products/bkm-005.jpg','The Pragmatic Programmer',1,'2026-12-30 06:32:42'),(308,66,'http://localhost:8001/storage/products/bkm-006.jpg','Clean Code',1,'2026-12-30 06:32:42'),(309,67,'http://localhost:8001/storage/products/bkm-007.jpg','Sapiens: A Brief History of Humankind',1,'2026-12-30 06:32:42'),(310,68,'http://localhost:8001/storage/products/bkm-008.jpg','Thinking, Fast and Slow',1,'2026-12-30 06:32:42'),(311,69,'http://localhost:8001/storage/products/bkm-009.jpg','Dune',1,'2026-12-30 06:32:42'),(312,70,'http://localhost:8001/storage/products/bkm-010.jpg','The Alchemist',1,'2026-12-30 06:32:42'),(313,71,'http://localhost:8001/storage/products/bkm-011.jpg','Shoe Dog: A Memoir',1,'2026-12-30 06:32:42'),(314,72,'http://localhost:8001/storage/products/bkm-012.jpg','Don\'t Make Me Think, Revisited',1,'2026-12-30 06:32:42');
/*!40000 ALTER TABLE `product_images` ENABLE KEYS */;
UNLOCK TABLES;

--
-- Table structure for table `products`
--

DROP TABLE IF EXISTS `products`;
/*!40101 SET @saved_cs_client     = @@character_set_client */;
/*!50503 SET character_set_client = utf8mb4 */;
CREATE TABLE `products` (
  `id` bigint unsigned NOT NULL AUTO_INCREMENT,
  `name` varchar(200) COLLATE utf8mb4_unicode_ci NOT NULL,
  `sku` varchar(100) COLLATE utf8mb4_unicode_ci DEFAULT NULL,
  `description` text COLLATE utf8mb4_unicode_ci,
  `color` varchar(100) COLLATE utf8mb4_unicode_ci DEFAULT NULL,
  `material` varchar(100) COLLATE utf8mb4_unicode_ci DEFAULT NULL,
  `brand` varchar(100) COLLATE utf8mb4_unicode_ci DEFAULT NULL,
  `size` varchar(100) COLLATE utf8mb4_unicode_ci DEFAULT NULL,
  `weight` varchar(100) COLLATE utf8mb4_unicode_ci DEFAULT NULL,
  `dimensions` varchar(150) COLLATE utf8mb4_unicode_ci DEFAULT NULL,
  `highlight_1` varchar(255) COLLATE utf8mb4_unicode_ci DEFAULT NULL,
  `highlight_2` varchar(255) COLLATE utf8mb4_unicode_ci DEFAULT NULL,
  `highlight_3` varchar(255) COLLATE utf8mb4_unicode_ci DEFAULT NULL,
  `highlight_4` varchar(255) COLLATE utf8mb4_unicode_ci DEFAULT NULL,
  `discount_percent` decimal(5,2) DEFAULT NULL,
  `discount_starts_at` timestamp NULL DEFAULT NULL,
  `discount_ends_at` timestamp NULL DEFAULT NULL,
  `price` decimal(18,2) NOT NULL,
  `currency` char(3) COLLATE utf8mb4_unicode_ci NOT NULL DEFAULT 'USD',
  `stock_quantity` int NOT NULL DEFAULT '0',
  `image_url` varchar(500) COLLATE utf8mb4_unicode_ci DEFAULT NULL,
  `is_active` tinyint(1) NOT NULL DEFAULT '1',
  `category_id` bigint unsigned DEFAULT NULL,
  `created_at` timestamp NULL DEFAULT NULL,
  `updated_at` timestamp NULL DEFAULT NULL,
  PRIMARY KEY (`id`),
  KEY `idx_products_category` (`category_id`),
  KEY `products_is_active_index` (`is_active`),
  KEY `products_category_id_index` (`category_id`),
  KEY `products_created_at_index` (`created_at`),
  KEY `products_is_active_created_at_index` (`is_active`,`created_at`),
  KEY `products_is_active_category_id_index` (`is_active`,`category_id`),
  FULLTEXT KEY `ft_products_name_desc` (`name`,`description`),
  CONSTRAINT `products_category_id_foreign` FOREIGN KEY (`category_id`) REFERENCES `categories` (`id`) ON DELETE SET NULL
) ENGINE=InnoDB AUTO_INCREMENT=127 DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;
/*!40101 SET character_set_client = @saved_cs_client */;

--
-- Dumping data for table `products`
--

LOCK TABLES `products` WRITE;
/*!40000 ALTER TABLE `products` DISABLE KEYS */;
INSERT INTO `products` VALUES (1,'Apple MacBook Pro 14 Inch Space Grey','ELC-001','The MacBook Pro 14 Inch in Space Grey is a powerful and sleek laptop, featuring Apple\'s M1 Pro chip for exceptional performance and a stunning Retina display.','Grey','Aluminum & Glass','Apple','Standard','900g','20.0 x 9.5 x 14.8 cm','3 year warranty','Ships in 2 weeks','90 days return policy','3.7/5 customer rating',NULL,NULL,NULL,1999.99,'USD',24,'http://localhost:8001/storage/products/elc-001.webp',1,1,'2026-12-30 06:27:57','2026-12-30 06:32:41'),(2,'Asus Zenbook Pro Dual Screen Laptop','ELC-002','The Asus Zenbook Pro Dual Screen Laptop is a high-performance device with dual screens, providing productivity and versatility for creative professionals.','Classic Finish','Aluminum & Glass','Asus','Standard','900g','16.6 x 11.5 x 10.9 cm','3 year warranty','Ships in 1 month','7 days return policy','4.0/5 customer rating',NULL,NULL,NULL,1799.99,'USD',45,'http://localhost:8001/storage/products/elc-002.webp',1,1,'2026-12-30 06:27:57','2026-12-30 06:32:41'),(3,'Huawei Matebook X Pro','ELC-003','The Huawei Matebook X Pro is a slim and stylish laptop with a high-resolution touchscreen display, offering a premium experience for users on the go.','Classic Finish','Aluminum & Glass','Huawei','Standard','900g','18.2 x 22.8 x 17.3 cm','No warranty','Ships overnight','60 days return policy','5.0/5 customer rating',NULL,NULL,NULL,1399.99,'USD',75,'http://localhost:8001/storage/products/elc-003.webp',1,1,'2026-12-30 06:27:57','2026-12-30 06:32:41'),(4,'iPad Mini 2021 Starlight','ELC-004','The iPad Mini 2021 in Starlight is a compact and powerful tablet from Apple. Featuring a stunning Retina display, powerful A-series chip, and a sleek design, it offers a premium tablet experience.','Classic Finish','Aluminum & Glass','Apple','Standard','500g','17.0 x 5.3 x 29.6 cm','2 year warranty','Ships in 1-2 business days','No return policy','3.2/5 customer rating',NULL,NULL,NULL,499.99,'USD',47,'http://localhost:8001/storage/products/elc-004.webp',1,1,'2026-12-30 06:27:57','2026-12-30 06:32:41'),(5,'Samsung Galaxy Tab S8 Plus Grey','ELC-005','The Samsung Galaxy Tab S8 Plus in Grey is a high-performance Android tablet by Samsung. With a large AMOLED display, powerful processor, and S Pen support, it\'s ideal for productivity and entertainment.','Grey','Aluminum & Glass','Samsung','Standard','100g','6.1 x 25.9 x 26.9 cm','3 months warranty','Ships in 2 weeks','7 days return policy','4.7/5 customer rating',NULL,NULL,NULL,599.99,'USD',62,'http://localhost:8001/storage/products/elc-005.webp',1,1,'2026-12-30 06:27:57','2026-12-30 06:32:41'),(6,'iPhone 5s','ELC-006','The iPhone 5s is a classic smartphone known for its compact design and advanced features during its release. While it\'s an older model, it still provides a reliable user experience.','Classic Finish','Aluminum & Glass','Apple','Standard','200g','5.3 x 18.4 x 17.7 cm','Lifetime warranty','Ships in 1 month','60 days return policy','2.8/5 customer rating',NULL,NULL,NULL,199.99,'USD',25,'http://localhost:8001/storage/products/elc-006.webp',1,1,'2026-12-30 06:27:57','2026-12-30 06:32:42'),(7,'iPhone 6','ELC-007','The iPhone 6 is a stylish and capable smartphone with a larger display and improved performance. It introduced new features and design elements, making it a popular choice in its time.','Classic Finish','Aluminum & Glass','Apple','Standard','700g','11.0 x 9.1 x 9.7 cm','1 month warranty','Ships overnight','7 days return policy','3.4/5 customer rating',NULL,NULL,NULL,299.99,'USD',60,'http://localhost:8001/storage/products/elc-007.webp',1,1,'2026-12-30 06:27:57','2026-12-30 06:32:42'),(8,'iPhone 13 Pro','ELC-008','The iPhone 13 Pro is a cutting-edge smartphone with a powerful camera system, high-performance chip, and stunning display. It offers advanced features for users who demand top-notch technology.','Classic Finish','Aluminum & Glass','Apple','Standard','800g','12.6 x 5.3 x 14.3 cm','3 year warranty','Ships in 2 weeks','7 days return policy','4.1/5 customer rating',NULL,NULL,NULL,1099.99,'USD',56,'http://localhost:8001/storage/products/elc-008.webp',1,1,'2026-12-30 06:27:57','2026-12-30 06:32:42'),(9,'Amazon Echo Plus','ELC-009','The Amazon Echo Plus is a smart speaker with built-in Alexa voice control. It features premium sound quality and serves as a hub for controlling smart home devices.','Classic Finish','Aluminum & Glass','Amazon','Standard','500g','12.7 x 15.2 x 27.5 cm','6 months warranty','Ships in 1 week','7 days return policy','5.0/5 customer rating',NULL,NULL,NULL,99.99,'USD',61,'http://localhost:8001/storage/products/elc-009.webp',1,1,'2026-12-30 06:27:57','2026-12-30 06:32:42'),(10,'Apple Airpods','ELC-010','The Apple Airpods offer a seamless wireless audio experience. With easy pairing, high-quality sound, and Siri integration, they are perfect for on-the-go listening.','Classic Finish','Aluminum & Glass','Apple','Standard','400g','25.8 x 18.4 x 11.5 cm','3 year warranty','Ships in 3-5 business days','No return policy','4.2/5 customer rating',15.54,'2026-12-29 06:32:42','2027-01-29 06:32:42',129.99,'USD',67,'http://localhost:8001/storage/products/elc-010.webp',1,1,'2026-12-30 06:27:57','2026-12-30 06:32:42'),(11,'Apple AirPods Max Silver','ELC-011','The Apple AirPods Max in Silver are premium over-ear headphones with high-fidelity audio, adaptive EQ, and active noise cancellation. Experience immersive sound in style.','Silver','Aluminum & Glass','Apple','Standard','200g','24.9 x 14.9 x 27.5 cm','No warranty','Ships in 2 weeks','No return policy','3.5/5 customer rating',NULL,NULL,NULL,549.99,'USD',59,'http://localhost:8001/storage/products/elc-011.webp',1,1,'2026-12-30 06:27:57','2026-12-30 06:32:42'),(12,'Apple Airpower Wireless Charger','ELC-012','The Apple AirPower Wireless Charger provides a convenient way to charge your compatible Apple devices wirelessly. Simply place your devices on the charging mat for effortless charging.','Classic Finish','Aluminum & Glass','Apple','Standard','500g','25.2 x 25.4 x 11.0 cm','2 year warranty','Ships in 1 week','90 days return policy','3.7/5 customer rating',NULL,NULL,NULL,79.99,'USD',10,'http://localhost:8001/storage/products/elc-012.webp',1,1,'2026-12-30 06:27:57','2026-12-30 06:32:42'),(13,'Blue & Black Check Shirt','FSH-001','The Blue & Black Check Shirt is a stylish and comfortable men\'s shirt featuring a classic check pattern. Made from high-quality fabric, it\'s suitable for both casual and semi-formal occasions.','Black','Premium Fabric Blend','Fashion Trends','Standard','400g','27.5 x 23.7 x 28.6 cm','3 year warranty','Ships in 3-5 business days','30 days return policy','3.6/5 customer rating',15.35,'2026-12-29 06:32:42','2027-01-29 06:32:42',29.99,'USD',38,'http://localhost:8001/storage/products/fsh-001.webp',1,2,'2026-12-30 06:27:57','2026-12-30 06:32:42'),(14,'Gigabyte Aorus Men Tshirt','FSH-002','The Gigabyte Aorus Men Tshirt is a cool and casual shirt for gaming enthusiasts. With the Aorus logo and sleek design, it\'s perfect for expressing your gaming style.','Classic Finish','Premium Fabric Blend','Gigabyte','Standard','400g','22.3 x 26.5 x 13.3 cm','3 year warranty','Ships overnight','30 days return policy','3.2/5 customer rating',NULL,NULL,NULL,24.99,'USD',90,'http://localhost:8001/storage/products/fsh-002.webp',1,2,'2026-12-30 06:27:57','2026-12-30 06:32:42'),(15,'Nike Air Jordan 1 Red And Black','FSH-003','The Nike Air Jordan 1 in Red and Black is an iconic basketball sneaker known for its stylish design and high-performance features, making it a favorite among sneaker enthusiasts and athletes.','Black','Premium Fabric Blend','Nike','Standard','300g','17.4 x 9.5 x 27.0 cm','1 year warranty','Ships in 1 week','No return policy','4.8/5 customer rating',NULL,NULL,NULL,149.99,'USD',10,'http://localhost:8001/storage/products/fsh-003.webp',1,2,'2026-12-30 06:27:57','2026-12-30 06:32:42'),(16,'Nike Baseball Cleats','FSH-004','Nike Baseball Cleats are designed for maximum traction and performance on the baseball field. They provide stability and support for players during games and practices.','Classic Finish','Premium Fabric Blend','Nike','Standard','900g','11.8 x 26.6 x 19.6 cm','6 months warranty','Ships in 2 weeks','No return policy','3.9/5 customer rating',18.04,'2026-12-29 06:32:42','2027-01-29 06:32:42',79.99,'USD',12,'http://localhost:8001/storage/products/fsh-004.webp',1,2,'2026-12-30 06:27:57','2026-12-30 06:32:42'),(17,'Brown Leather Belt Watch','FSH-005','The Brown Leather Belt Watch is a stylish timepiece with a classic design. Featuring a genuine leather strap and a sleek dial, it adds a touch of sophistication to your look.','Brown','Genuine Leather','Fashion Timepieces','Standard','1000g','16.6 x 6.2 x 20.2 cm','1 year warranty','Ships in 1 month','30 days return policy','4.2/5 customer rating',NULL,NULL,NULL,89.99,'USD',32,'http://localhost:8001/storage/products/fsh-005.webp',1,2,'2026-12-30 06:27:57','2026-12-30 06:32:42'),(18,'Longines Master Collection','FSH-006','The Longines Master Collection is an elegant and refined watch known for its precision and craftsmanship. With a timeless design, it\'s a symbol of luxury and sophistication.','Classic Finish','Premium Fabric Blend','Longines','Standard','400g','15.4 x 10.1 x 20.3 cm','1 week warranty','Ships in 1-2 business days','7 days return policy','3.9/5 customer rating',NULL,NULL,NULL,1499.99,'USD',100,'http://localhost:8001/storage/products/fsh-006.webp',1,2,'2026-12-30 06:27:57','2026-12-30 06:32:42'),(19,'Black Women\'s Gown','FSH-007','The Black Women\'s Gown is an elegant and timeless evening gown. With a sleek black design, it\'s perfect for formal events and special occasions, exuding sophistication and style.','Black','Premium Fabric Blend','ShopMart Select','Standard','200g','7.9 x 9.0 x 25.8 cm','Lifetime warranty','Ships in 1 week','No return policy','3.6/5 customer rating',10.48,'2026-12-29 06:32:42','2027-01-29 06:32:42',129.99,'USD',25,'http://localhost:8001/storage/products/fsh-007.webp',1,2,'2026-12-30 06:27:57','2026-12-30 06:32:42'),(20,'Corset Leather With Skirt','FSH-008','The Corset Leather With Skirt is a bold and edgy ensemble that combines a stylish corset with a matching skirt. Ideal for fashion-forward individuals, it makes a statement at any event.','Classic Finish','Genuine Leather','ShopMart Select','Standard','100g','6.0 x 12.6 x 11.6 cm','2 year warranty','Ships overnight','30 days return policy','3.1/5 customer rating',NULL,NULL,NULL,89.99,'USD',30,'http://localhost:8001/storage/products/fsh-008.webp',1,2,'2026-12-30 06:27:57','2026-12-30 06:32:42'),(21,'Blue Women\'s Handbag','FSH-009','The Blue Women\'s Handbag is a stylish and spacious accessory for everyday use. With a vibrant blue color and multiple compartments, it combines fashion and functionality.','Blue','Premium Fabric Blend','Fashionista','Standard','700g','14.1 x 11.9 x 25.7 cm','1 year warranty','Ships in 1 week','7 days return policy','2.9/5 customer rating',NULL,NULL,NULL,49.99,'USD',76,'http://localhost:8001/storage/products/fsh-009.webp',1,2,'2026-12-30 06:27:57','2026-12-30 06:32:42'),(22,'Heshe Women\'s Leather Bag','FSH-010','The Heshe Women\'s Leather Bag is a luxurious and high-quality leather bag for the sophisticated woman. With a timeless design and durable craftsmanship, it\'s a versatile accessory.','Classic Finish','Genuine Leather','Heshe','Standard','300g','28.7 x 20.6 x 6.6 cm','5 year warranty','Ships overnight','90 days return policy','4.9/5 customer rating',NULL,NULL,NULL,129.99,'USD',99,'http://localhost:8001/storage/products/fsh-010.webp',1,2,'2026-12-30 06:27:57','2026-12-30 06:32:42'),(23,'Black Sun Glasses','FSH-011','The Black Sun Glasses are a classic and stylish choice, featuring a sleek black frame and tinted lenses. They provide both UV protection and a fashionable look.','Black','Tempered Glass','Fashion Shades','Standard','100g','18.5 x 15.7 x 10.1 cm','No warranty','Ships in 1-2 business days','7 days return policy','4.4/5 customer rating',NULL,NULL,NULL,29.99,'USD',60,'http://localhost:8001/storage/products/fsh-011.webp',1,2,'2026-12-30 06:27:57','2026-12-30 06:32:42'),(24,'Black & Brown Slipper','FSH-012','The Black & Brown Slipper is a comfortable and stylish choice for casual wear. Featuring a blend of black and brown colors, it adds a touch of sophistication to your relaxation.','Black','Premium Fabric Blend','Comfort Trends','Standard','500g','21.4 x 26.2 x 17.0 cm','Lifetime warranty','Ships in 1 month','60 days return policy','2.5/5 customer rating',NULL,NULL,NULL,19.99,'USD',10,'http://localhost:8001/storage/products/fsh-012.webp',1,2,'2026-12-30 06:27:57','2026-12-30 06:32:42'),(25,'Annibale Colombo Bed','HOM-001','The Annibale Colombo Bed is a luxurious and elegant bed frame, crafted with high-quality materials for a comfortable and stylish bedroom.','Classic Finish','Wood, Metal & Ceramic','Annibale Colombo','Standard','1000g','28.2 x 25.4 x 17.3 cm','1 year warranty','Ships in 1 month','No return policy','4.8/5 customer rating',8.57,'2026-12-29 06:32:42','2027-01-29 06:32:42',1899.99,'USD',88,'http://localhost:8001/storage/products/hom-001.webp',1,3,'2026-12-30 06:27:57','2026-12-30 06:32:42'),(26,'Annibale Colombo Sofa','HOM-002','The Annibale Colombo Sofa is a sophisticated and comfortable seating option, featuring exquisite design and premium upholstery for your living room.','Classic Finish','Wood, Metal & Ceramic','Annibale Colombo','Standard','600g','12.8 x 20.6 x 19.1 cm','Lifetime warranty','Ships in 1 week','7 days return policy','3.9/5 customer rating',NULL,NULL,NULL,2499.99,'USD',60,'http://localhost:8001/storage/products/hom-002.webp',1,3,'2026-12-30 06:27:57','2026-12-30 06:32:42'),(27,'Bedside Table African Cherry','HOM-003','The Bedside Table in African Cherry is a stylish and functional addition to your bedroom, providing convenient storage space and a touch of elegance.','Classic Finish','Wood, Metal & Ceramic','Furniture Co.','Standard','200g','13.5 x 25.0 x 27.4 cm','5 year warranty','Ships overnight','7 days return policy','2.9/5 customer rating',NULL,NULL,NULL,299.99,'USD',64,'http://localhost:8001/storage/products/hom-003.webp',1,3,'2026-12-30 06:27:57','2026-12-30 06:32:42'),(28,'Decoration Swing','HOM-004','The Decoration Swing is a charming addition to your home decor. Crafted with intricate details, it adds a touch of elegance and whimsy to any room.','Classic Finish','Wood, Metal & Ceramic','ShopMart Select','Standard','400g','23.8 x 15.2 x 26.1 cm','1 week warranty','Ships in 1 month','90 days return policy','3.2/5 customer rating',10.41,'2026-12-29 06:32:42','2027-01-29 06:32:42',59.99,'USD',47,'http://localhost:8001/storage/products/hom-004.webp',1,3,'2026-12-30 06:27:57','2026-12-30 06:32:42'),(29,'Family Tree Photo Frame','HOM-005','The Family Tree Photo Frame is a sentimental and stylish way to display your cherished family memories. With multiple photo slots, it tells the story of your loved ones.','Classic Finish','Wood, Metal & Ceramic','ShopMart Select','Standard','100g','17.3 x 14.8 x 29.1 cm','1 month warranty','Ships in 2 weeks','No return policy','4.5/5 customer rating',NULL,NULL,NULL,29.99,'USD',77,'http://localhost:8001/storage/products/hom-005.webp',1,3,'2026-12-30 06:27:57','2026-12-30 06:32:42'),(30,'House Showpiece Plant','HOM-006','The House Showpiece Plant is an artificial plant that brings a touch of nature to your home without the need for maintenance. It adds greenery and style to any space.','Classic Finish','Wood, Metal & Ceramic','ShopMart Select','Standard','800g','8.6 x 14.6 x 17.2 cm','1 year warranty','Ships in 1 week','No return policy','4.7/5 customer rating',NULL,NULL,NULL,39.99,'USD',28,'http://localhost:8001/storage/products/hom-006.webp',1,3,'2026-12-30 06:27:57','2026-12-30 06:32:42'),(31,'Bamboo Spatula','HOM-007','The Bamboo Spatula is a versatile kitchen tool made from eco-friendly bamboo. Ideal for flipping, stirring, and serving various dishes.','Classic Finish','Natural Bamboo','ShopMart Select','Standard','300g','21.3 x 23.0 x 25.9 cm','1 month warranty','Ships overnight','60 days return policy','3.3/5 customer rating',NULL,NULL,NULL,7.99,'USD',37,'http://localhost:8001/storage/products/hom-007.webp',1,3,'2026-12-30 06:27:57','2026-12-30 06:32:42'),(32,'Black Aluminium Cup','HOM-008','The Black Aluminium Cup is a stylish and durable cup suitable for both hot and cold beverages. Its sleek black design adds a modern touch to your drinkware collection.','Black','Anodized Aluminum','ShopMart Select','Standard','700g','5.9 x 5.1 x 10.0 cm','1 year warranty','Ships overnight','30 days return policy','4.5/5 customer rating',NULL,NULL,NULL,5.99,'USD',75,'http://localhost:8001/storage/products/hom-008.webp',1,3,'2026-12-30 06:27:57','2026-12-30 06:32:42'),(33,'Black Whisk','HOM-009','The Black Whisk is a kitchen essential for whisking and beating ingredients. Its ergonomic handle and sleek design make it a practical and stylish tool.','Black','Wood, Metal & Ceramic','ShopMart Select','Standard','100g','13.0 x 6.0 x 20.6 cm','3 months warranty','Ships in 1 month','30 days return policy','3.9/5 customer rating',NULL,NULL,NULL,9.99,'USD',73,'http://localhost:8001/storage/products/hom-009.webp',1,3,'2026-12-30 06:27:57','2026-12-30 06:32:42'),(34,'Boxed Blender','HOM-010','The Boxed Blender is a powerful and compact blender perfect for smoothies, shakes, and more. Its convenient design and multiple functions make it a versatile kitchen appliance.','Classic Finish','Wood, Metal & Ceramic','ShopMart Select','Standard','100g','9.1 x 19.4 x 17.6 cm','5 year warranty','Ships in 1-2 business days','7 days return policy','4.6/5 customer rating',NULL,NULL,NULL,39.99,'USD',10,'http://localhost:8001/storage/products/hom-010.webp',1,3,'2026-12-30 06:27:57','2026-12-30 06:32:42'),(35,'Carbon Steel Wok','HOM-011','The Carbon Steel Wok is a versatile cooking pan suitable for stir-frying, sautéing, and deep frying. Its sturdy construction ensures even heat distribution for delicious meals.','Classic Finish','Stainless Steel','ShopMart Select','Standard','200g','27.7 x 7.5 x 10.1 cm','2 year warranty','Ships in 1-2 business days','7 days return policy','4.1/5 customer rating',NULL,NULL,NULL,29.99,'USD',40,'http://localhost:8001/storage/products/hom-011.webp',1,3,'2026-12-30 06:27:57','2026-12-30 06:32:42'),(36,'Chopping Board','HOM-012','The Chopping Board is an essential kitchen accessory for food preparation. Made from durable material, it provides a safe and hygienic surface for cutting and chopping.','Classic Finish','Wood, Metal & Ceramic','ShopMart Select','Standard','200g','15.6 x 6.9 x 8.5 cm','3 months warranty','Ships in 2 weeks','No return policy','3.7/5 customer rating',NULL,NULL,NULL,12.99,'USD',14,'http://localhost:8001/storage/products/hom-012.webp',1,3,'2026-12-30 06:27:57','2026-12-30 06:32:42'),(37,'American Football','SPT-001','The American Football is a classic ball used in American football games. It is designed for throwing and catching, making it an essential piece of equipment for the sport.','Classic Finish','Durable Composite','ShopMart Select','Standard','200g','6.9 x 5.8 x 22.0 cm','6 months warranty','Ships in 1 month','90 days return policy','4.9/5 customer rating',NULL,NULL,NULL,19.99,'USD',53,'http://localhost:8001/storage/products/spt-001.webp',1,4,'2026-12-30 06:27:57','2026-12-30 06:32:42'),(38,'Baseball Ball','SPT-002','The Baseball Ball is a standard baseball used in baseball games. It features a durable leather cover and is designed for pitching, hitting, and fielding in the game of baseball.','Classic Finish','Genuine Leather','ShopMart Select','Standard','500g','14.4 x 22.6 x 15.9 cm','6 months warranty','Ships in 1 week','30 days return policy','2.6/5 customer rating',NULL,NULL,NULL,8.99,'USD',100,'http://localhost:8001/storage/products/spt-002.webp',1,4,'2026-12-30 06:27:57','2026-12-30 06:32:42'),(39,'Baseball Glove','SPT-003','The Baseball Glove is a protective glove worn by baseball players. It is designed to catch and field the baseball, providing players with comfort and control during the game.','Classic Finish','Durable Composite','ShopMart Select','Standard','100g','23.8 x 11.1 x 5.8 cm','Lifetime warranty','Ships in 2 weeks','90 days return policy','4.0/5 customer rating',NULL,NULL,NULL,24.99,'USD',22,'http://localhost:8001/storage/products/spt-003.webp',1,4,'2026-12-30 06:27:57','2026-12-30 06:32:42'),(40,'Basketball','SPT-004','The Basketball is a standard ball used in basketball games. It is designed for dribbling, shooting, and passing in the game of basketball, suitable for both indoor and outdoor play.','Classic Finish','Durable Composite','ShopMart Select','Standard','700g','27.9 x 10.6 x 18.8 cm','1 year warranty','Ships in 1 week','90 days return policy','4.7/5 customer rating',NULL,NULL,NULL,14.99,'USD',75,'http://localhost:8001/storage/products/spt-004.webp',1,4,'2026-12-30 06:27:57','2026-12-30 06:32:42'),(41,'Basketball Rim','SPT-005','The Basketball Rim is a sturdy hoop and net assembly mounted on a basketball backboard. It provides a target for shooting and scoring in the game of basketball.','Classic Finish','Durable Composite','ShopMart Select','Standard','100g','15.8 x 20.9 x 7.3 cm','3 months warranty','Ships overnight','No return policy','4.6/5 customer rating',NULL,NULL,NULL,39.99,'USD',43,'http://localhost:8001/storage/products/spt-005.webp',1,4,'2026-12-30 06:27:57','2026-12-30 06:32:42'),(42,'Cricket Ball','SPT-006','The Cricket Ball is a hard leather ball used in the sport of cricket. It is bowled and batted in the game, and its hardness and seam contribute to the dynamics of cricket play.','Classic Finish','Genuine Leather','ShopMart Select','Standard','700g','28.5 x 20.8 x 17.7 cm','3 year warranty','Ships in 3-5 business days','7 days return policy','3.5/5 customer rating',NULL,NULL,NULL,12.99,'USD',30,'http://localhost:8001/storage/products/spt-006.webp',1,4,'2026-12-30 06:27:57','2026-12-30 06:32:42'),(43,'Cricket Bat','SPT-007','The Cricket Bat is an essential piece of cricket equipment used by batsmen to hit the cricket ball. It is made of wood and comes in various sizes and designs.','Classic Finish','Solid Wood','ShopMart Select','Standard','1000g','27.4 x 23.6 x 16.6 cm','1 year warranty','Ships in 1-2 business days','No return policy','3.2/5 customer rating',NULL,NULL,NULL,29.99,'USD',98,'http://localhost:8001/storage/products/spt-007.webp',1,4,'2026-12-30 06:27:57','2026-12-30 06:32:42'),(44,'Cricket Helmet','SPT-008','The Cricket Helmet is a protective headgear worn by cricket players, especially batsmen and wicketkeepers. It provides protection against fast bowling and bouncers.','Classic Finish','Durable Composite','ShopMart Select','Standard','1000g','6.3 x 6.2 x 21.7 cm','Lifetime warranty','Ships overnight','60 days return policy','4.7/5 customer rating',NULL,NULL,NULL,44.99,'USD',10,'http://localhost:8001/storage/products/spt-008.webp',1,4,'2026-12-30 06:27:57','2026-12-30 06:32:42'),(45,'Cricket Wicket','SPT-009','The Cricket Wicket is a set of three stumps and two bails, forming a wicket used in the sport of cricket. Batsmen aim to protect the wicket while scoring runs.','Classic Finish','Durable Composite','ShopMart Select','Standard','500g','16.0 x 15.2 x 22.8 cm','3 months warranty','Ships overnight','No return policy','4.7/5 customer rating',NULL,NULL,NULL,29.99,'USD',25,'http://localhost:8001/storage/products/spt-009.webp',1,4,'2026-12-30 06:27:57','2026-12-30 06:32:42'),(46,'Feather Shuttlecock','SPT-010','The Feather Shuttlecock is used in the sport of badminton. It features natural feathers and is designed for high-speed play, providing stability and accuracy during matches.','Classic Finish','Durable Composite','ShopMart Select','Standard','400g','19.6 x 23.7 x 18.6 cm','3 year warranty','Ships in 1-2 business days','60 days return policy','2.9/5 customer rating',NULL,NULL,NULL,5.99,'USD',95,'http://localhost:8001/storage/products/spt-010.webp',1,4,'2026-12-30 06:27:57','2026-12-30 06:32:42'),(47,'Football','SPT-011','The Football, also known as a soccer ball, is the standard ball used in the sport of football (soccer). It is designed for kicking and passing in the game.','Classic Finish','Durable Composite','ShopMart Select','Standard','100g','28.9 x 23.0 x 11.7 cm','Lifetime warranty','Ships overnight','7 days return policy','3.3/5 customer rating',NULL,NULL,NULL,17.99,'USD',96,'http://localhost:8001/storage/products/spt-011.webp',1,4,'2026-12-30 06:27:57','2026-12-30 06:32:42'),(48,'Golf Ball','SPT-012','The Golf Ball is a small ball used in the sport of golf. It features dimples on its surface, providing aerodynamic lift and distance when struck by a golf club.','Classic Finish','Durable Composite','ShopMart Select','Standard','300g','24.9 x 23.4 x 12.5 cm','1 year warranty','Ships in 3-5 business days','No return policy','4.3/5 customer rating',NULL,NULL,NULL,9.99,'USD',84,'http://localhost:8001/storage/products/spt-012.webp',1,4,'2026-12-30 06:27:57','2026-12-30 06:32:42'),(49,'Essence Mascara Lash Princess','BTH-001','The Essence Mascara Lash Princess is a popular mascara known for its volumizing and lengthening effects. Achieve dramatic lashes with this long-lasting and cruelty-free formula.','Classic Finish','Dermatologist-Tested Formula','Essence','Standard','400g','15.1 x 13.1 x 23.0 cm','1 week warranty','Ships in 3-5 business days','No return policy','2.6/5 customer rating',10.48,'2026-12-29 06:32:42','2027-01-29 06:32:42',9.99,'USD',99,'http://localhost:8001/storage/products/bth-001.webp',1,5,'2026-12-30 06:27:57','2026-12-30 06:32:42'),(50,'Eyeshadow Palette with Mirror','BTH-002','The Eyeshadow Palette with Mirror offers a versatile range of eyeshadow shades for creating stunning eye looks. With a built-in mirror, it\'s convenient for on-the-go makeup application.','Classic Finish','Dermatologist-Tested Formula','Glamour Beauty','Standard','900g','9.3 x 22.5 x 27.7 cm','1 year warranty','Ships in 2 weeks','7 days return policy','2.9/5 customer rating',NULL,NULL,NULL,19.99,'USD',34,'http://localhost:8001/storage/products/bth-002.webp',1,5,'2026-12-30 06:27:57','2026-12-30 06:32:42'),(51,'Powder Canister','BTH-003','The Powder Canister is a finely milled setting powder designed to set makeup and control shine. With a lightweight and translucent formula, it provides a smooth and matte finish.','Classic Finish','Dermatologist-Tested Formula','Velvet Touch','Standard','800g','29.3 x 27.9 x 20.6 cm','3 months warranty','Ships in 1-2 business days','No return policy','4.6/5 customer rating',NULL,NULL,NULL,14.99,'USD',89,'http://localhost:8001/storage/products/bth-003.webp',1,5,'2026-12-30 06:27:57','2026-12-30 06:32:42'),(52,'Red Lipstick','BTH-004','The Red Lipstick is a classic and bold choice for adding a pop of color to your lips. With a creamy and pigmented formula, it provides a vibrant and long-lasting finish.','Red','Dermatologist-Tested Formula','Chic Cosmetics','Standard','100g','18.1 x 28.4 x 22.2 cm','3 year warranty','Ships in 1 week','7 days return policy','4.4/5 customer rating',12.16,'2026-12-29 06:32:42','2027-01-29 06:32:42',12.99,'USD',91,'http://localhost:8001/storage/products/bth-004.webp',1,5,'2026-12-30 06:27:57','2026-12-30 06:32:42'),(53,'Red Nail Polish','BTH-005','The Red Nail Polish offers a rich and glossy red hue for vibrant and polished nails. With a quick-drying formula, it provides a salon-quality finish at home.','Red','Dermatologist-Tested Formula','Nail Couture','Standard','800g','21.6 x 16.5 x 29.8 cm','1 month warranty','Ships overnight','No return policy','4.3/5 customer rating',NULL,NULL,NULL,8.99,'USD',79,'http://localhost:8001/storage/products/bth-005.webp',1,5,'2026-12-30 06:27:57','2026-12-30 06:32:42'),(54,'Calvin Klein CK One','BTH-006','CK One by Calvin Klein is a classic unisex fragrance, known for its fresh and clean scent. It\'s a versatile fragrance suitable for everyday wear.','Classic Finish','Dermatologist-Tested Formula','Calvin Klein','Standard','700g','29.4 x 27.8 x 20.7 cm','1 week warranty','Ships overnight','90 days return policy','4.4/5 customer rating',NULL,NULL,NULL,49.99,'USD',29,'http://localhost:8001/storage/products/bth-006.webp',1,5,'2026-12-30 06:27:57','2026-12-30 06:32:42'),(55,'Chanel Coco Noir Eau De','BTH-007','Coco Noir by Chanel is an elegant and mysterious fragrance, featuring notes of grapefruit, rose, and sandalwood. Perfect for evening occasions.','Rose','Solid Wood','Chanel','Standard','700g','24.5 x 25.7 x 26.0 cm','3 year warranty','Ships overnight','No return policy','4.3/5 customer rating',16.51,'2026-12-29 06:32:42','2027-01-29 06:32:42',129.99,'USD',58,'http://localhost:8001/storage/products/bth-007.webp',1,5,'2026-12-30 06:27:57','2026-12-30 06:32:42'),(56,'Dior J\'adore','BTH-008','J\'adore by Dior is a luxurious and floral fragrance, known for its blend of ylang-ylang, rose, and jasmine. It embodies femininity and sophistication.','Rose','Dermatologist-Tested Formula','Dior','Standard','400g','27.7 x 28.3 x 11.8 cm','1 week warranty','Ships in 2 weeks','7 days return policy','3.8/5 customer rating',NULL,NULL,NULL,89.99,'USD',98,'http://localhost:8001/storage/products/bth-008.webp',1,5,'2026-12-30 06:27:57','2026-12-30 06:32:42'),(57,'Dolce Shine Eau de','BTH-009','Dolce Shine by Dolce & Gabbana is a vibrant and fruity fragrance, featuring notes of mango, jasmine, and blonde woods. It\'s a joyful and youthful scent.','Classic Finish','Solid Wood','Dolce & Gabbana','Standard','600g','27.3 x 29.9 x 18.3 cm','3 year warranty','Ships in 1 month','7 days return policy','4.0/5 customer rating',NULL,NULL,NULL,69.99,'USD',10,'http://localhost:8001/storage/products/bth-009.webp',1,5,'2026-12-30 06:27:57','2026-12-30 06:32:42'),(58,'Attitude Super Leaves Hand Soap','BTH-010','Attitude Super Leaves Hand Soap is a natural and nourishing hand soap enriched with the goodness of super leaves. It cleanses and moisturizes your hands, leaving them feeling fresh and soft.','Classic Finish','Dermatologist-Tested Formula','Attitude','Standard','100g','14.1 x 8.3 x 16.6 cm','6 months warranty','Ships overnight','60 days return policy','3.2/5 customer rating',18.49,'2026-12-29 06:32:42','2027-01-29 06:32:42',8.99,'USD',94,'http://localhost:8001/storage/products/bth-010.webp',1,5,'2026-12-30 06:27:57','2026-12-30 06:32:42'),(59,'Olay Ultra Moisture Shea Butter Body Wash','BTH-011','Olay Ultra Moisture Shea Butter Body Wash is a luxurious body wash that hydrates and nourishes your skin with the moisturizing power of shea butter. Enjoy a rich lather and silky-smooth skin.','Classic Finish','Silk Blend','Olay','Standard','400g','25.2 x 28.3 x 11.9 cm','1 year warranty','Ships in 1-2 business days','30 days return policy','4.5/5 customer rating',NULL,NULL,NULL,12.99,'USD',34,'http://localhost:8001/storage/products/bth-011.webp',1,5,'2026-12-30 06:27:57','2026-12-30 06:32:42'),(60,'Vaseline Men Body and Face Lotion','BTH-012','Vaseline Men Body and Face Lotion is a specially formulated lotion designed to provide long-lasting moisture to men\'s skin. It absorbs quickly and helps keep the skin hydrated and healthy.','Classic Finish','Dermatologist-Tested Formula','Vaseline','Standard','400g','21.8 x 17.4 x 24.8 cm','Lifetime warranty','Ships overnight','90 days return policy','3.2/5 customer rating',NULL,NULL,NULL,9.99,'USD',95,'http://localhost:8001/storage/products/bth-012.webp',1,5,'2026-12-30 06:27:57','2026-12-30 06:32:42'),(61,'Atomic Habits','BKM-001','An easy and proven way to build good habits and break bad ones. Drawing on biology, psychology, and neuroscience, James Clear presents a practical framework for improving every day through tiny compounding changes.','White / Gold','Hardcover','James Clear','320 Pages','520g','15.9 x 23.6 x 2.8 cm','Practical 4-step habit loop','Real-world stories & frameworks','Over 15 million copies sold','320-page hardcover edition',15.00,'2026-12-29 06:32:42','2027-01-29 06:32:42',16.99,'USD',95,'http://localhost:8001/storage/products/bkm-001.jpg',1,6,'2026-12-30 06:27:57','2026-12-30 06:32:42'),(62,'Deep Work','BKM-002','Rules for focused success in a distracted world. Deep Work shows how cultivating intense concentration lets you master complex skills and produce extraordinary results in less time.','Navy / Yellow','Hardcover','Cal Newport','304 Pages','480g','15.2 x 22.9 x 2.5 cm','Four actionable deep-work rules','Digital minimalism strategies','Time-blocking schedule methods','Ideal for builders & students',NULL,NULL,NULL,18.50,'USD',70,'http://localhost:8001/storage/products/bkm-002.jpg',1,6,'2026-12-30 06:27:57','2026-12-30 06:27:57'),(63,'The Design of Everyday Things','BKM-003','The classic, revised guide to human-centered design explaining why some products satisfy customers while others frustrate them through affordances, signifiers, and clear feedback.','Red / Cream','Paperback','Don Norman','368 Pages','430g','14.0 x 21.0 x 2.5 cm','Revised & expanded edition','Foundational UX & product classic','Illustrated real-life examples','Essential for designers & engineers',10.00,'2026-12-29 06:32:42','2027-01-29 06:32:42',19.99,'USD',62,'http://localhost:8001/storage/products/bkm-003.jpg',1,6,'2026-12-30 06:27:57','2026-12-30 06:32:42'),(64,'Designing Data-Intensive Applications','BKM-004','The big ideas behind reliable, scalable, and maintainable systems. Covers databases, replication, partitioning, transactions, distributed consensus, batch, and stream processing in clear depth.','White / Red','Paperback','Martin Kleppmann','616 Pages','1.05kg','17.8 x 23.3 x 3.2 cm','616 pages of core architecture','Covers SQL, NoSQL & streaming','Deep distributed systems guide','Industry-standard engineering book',12.00,'2026-12-29 06:32:42','2027-01-29 06:32:42',44.99,'USD',40,'http://localhost:8001/storage/products/bkm-004.jpg',1,6,'2026-12-30 06:27:57','2026-12-30 06:32:42'),(65,'The Pragmatic Programmer','BKM-005','20th Anniversary Edition packed with timeless software craftsmanship tips — from personal responsibility and career development to architectural techniques for adaptable, easy-to-reuse code.','Black / White','Hardcover','David Thomas & Andrew Hunt','352 Pages','740g','18.5 x 23.6 x 2.5 cm','20th Anniversary updated edition','Practical debugging & design tips','Language-agnostic principles','Durable hardcover reference',NULL,NULL,NULL,42.00,'USD',48,'http://localhost:8001/storage/products/bkm-005.jpg',1,6,'2026-12-30 06:27:57','2026-12-30 06:27:57'),(66,'Clean Code','BKM-006','A handbook of agile software craftsmanship teaching how to distinguish good code from bad, write clean readable functions, name things well, refactor safely, and structure unit tests.','White / Blue','Paperback','Robert C. Martin','464 Pages','710g','17.8 x 23.2 x 2.6 cm','Complete code case studies','Naming, functions & error handling','Unit testing & refactoring guide','464 comprehensive pages',NULL,NULL,NULL,39.50,'USD',55,'http://localhost:8001/storage/products/bkm-006.jpg',1,6,'2026-12-30 06:27:57','2026-12-30 06:27:57'),(67,'Sapiens: A Brief History of Humankind','BKM-007','A sweeping narrative tracing how Homo sapiens evolved from an insignificant primate into the dominant force on Earth through the Cognitive, Agricultural, and Scientific Revolutions.','White / Crimson','Hardcover','Yuval Noah Harari','464 Pages','680g','15.2 x 22.9 x 3.6 cm','Global #1 bestselling nonfiction','Rich maps, timelines & illustrations','Accessible engaging storytelling','464-page hardcover edition',15.00,'2026-12-29 06:32:42','2027-01-29 06:32:42',21.00,'USD',84,'http://localhost:8001/storage/products/bkm-007.jpg',1,6,'2026-12-30 06:27:57','2026-12-30 06:32:42'),(68,'Thinking, Fast and Slow','BKM-008','Nobel laureate Daniel Kahneman reveals the two systems that drive how we think — fast intuitive judgment and slow analytical reasoning — and how cognitive biases shape our decisions.','White / Blue','Paperback','Daniel Kahneman','499 Pages','410g','14.0 x 21.0 x 3.0 cm','Written by a Nobel laureate','Explores System 1 & System 2','Landmark behavioral economics','499-page trade paperback',NULL,NULL,NULL,17.99,'USD',76,'http://localhost:8001/storage/products/bkm-008.jpg',1,6,'2026-12-30 06:27:57','2026-12-30 06:27:57'),(69,'Dune','BKM-009','The monumental science-fiction epic set on the desert planet Arrakis, following young Paul Atreides amid political intrigue, ecology, power, and survival across the galaxy.','Amber / Blue','Paperback','Frank Herbert','688 Pages','460g','10.6 x 17.3 x 3.8 cm','Hugo & Nebula Award winner','688-page complete novel','Includes maps & appendices','Iconic modern sci-fi classic',10.00,'2026-12-29 06:32:42','2027-01-29 06:32:42',14.99,'USD',110,'http://localhost:8001/storage/products/bkm-009.jpg',1,6,'2026-12-30 06:27:57','2026-12-30 06:32:42'),(70,'The Alchemist','BKM-010','An enchanting fable about Santiago, an Andalusian shepherd boy who journeys to the Egyptian pyramids in search of treasure and discovers the meaning of following his Personal Legend.','Orange / Gold','Paperback','Paulo Coelho','208 Pages','240g','13.5 x 20.3 x 1.5 cm','25th Anniversary edition','Translated into 80+ languages','Inspiring timeless fable','208 easy-to-carry pages',NULL,NULL,NULL,13.99,'USD',125,'http://localhost:8001/storage/products/bkm-010.jpg',1,6,'2026-12-30 06:27:57','2026-12-30 06:27:57'),(71,'Shoe Dog: A Memoir','BKM-011','The candid, gripping memoir of Nike creator Phil Knight recounting the chaotic early days, bold risks, close calls, and unforgettable team behind one of the world’s iconic brands.','White / Red','Paperback','Phil Knight','400 Pages','380g','13.5 x 21.0 x 2.7 cm','New York Times #1 bestseller','Honest founder story','400 engaging pages','Includes photo insert',NULL,NULL,NULL,18.00,'USD',68,'http://localhost:8001/storage/products/bkm-011.jpg',1,6,'2026-12-30 06:27:57','2026-12-30 06:27:57'),(72,'Don\'t Make Me Think, Revisited','BKM-012','A common-sense approach to web and mobile usability that teaches how real people scan pages, spot navigation clues, and expect effortless interactions online.','White / Red','Paperback','Steve Krug','216 Pages','440g','17.8 x 22.9 x 1.4 cm','Full-color illustrated edition','Includes mobile usability guide','Quick, witty, practical read','Trusted by product teams',10.00,'2026-12-29 06:32:42','2027-01-29 06:32:42',36.00,'USD',50,'http://localhost:8001/storage/products/bkm-012.jpg',1,6,'2026-12-30 06:27:57','2026-12-30 06:32:42'),(73,'Noise-Canceling Earbuds Pro','ELEC-F01FCE','Thoughtfully crafted Noise-Canceling Earbuds Pro by SoundCore. Designed for everyday reliability, modern aesthetics, and lasting comfort.','Black','Premium Grade','SoundCore',NULL,NULL,NULL,NULL,NULL,NULL,NULL,15.00,'2026-12-29 09:47:59','2027-01-13 09:47:59',129.99,'USD',25,'https://images.unsplash.com/photo-1590658268037-6bf12165a8df?auto=format&fit=crop&w=800&q=80',1,1,'2026-12-30 09:47:59','2026-12-30 09:47:59'),(74,'Mechanical RGB Keyboard 75%','ELEC-AB8AE8','Thoughtfully crafted Mechanical RGB Keyboard 75% by KeyForge. Designed for everyday reliability, modern aesthetics, and lasting comfort.','White','Premium Grade','KeyForge',NULL,NULL,NULL,NULL,NULL,NULL,NULL,0.00,NULL,NULL,94.99,'USD',30,'https://images.unsplash.com/photo-1511467687858-23d96c32e4ae?auto=format&fit=crop&w=800&q=80',1,1,'2026-12-30 09:47:59','2026-12-30 09:47:59'),(75,'Minimalist Leather Crossbody Bag','FASH-7B5655','Thoughtfully crafted Minimalist Leather Crossbody Bag by Atelier. Designed for everyday reliability, modern aesthetics, and lasting comfort.','Black','Premium Grade','Atelier',NULL,NULL,NULL,NULL,NULL,NULL,NULL,10.00,'2026-12-29 09:47:59','2027-01-13 09:47:59',79.50,'USD',18,'https://images.unsplash.com/photo-1548036328-c9fa89d128fa?auto=format&fit=crop&w=800&q=80',1,2,'2026-12-30 09:47:59','2026-12-30 09:47:59'),(76,'Classic Polarized Sunglasses','FASH-307DB3','Thoughtfully crafted Classic Polarized Sunglasses by Solstice. Designed for everyday reliability, modern aesthetics, and lasting comfort.','White','Premium Grade','Solstice',NULL,NULL,NULL,NULL,NULL,NULL,NULL,0.00,NULL,NULL,49.99,'USD',40,'https://images.unsplash.com/photo-1511499767150-a48a237f0083?auto=format&fit=crop&w=800&q=80',1,2,'2026-12-30 09:47:59','2026-12-30 09:47:59'),(77,'Ceramic Pour-Over Coffee Set','HOME-98EFD3','Thoughtfully crafted Ceramic Pour-Over Coffee Set by KintoHome. Designed for everyday reliability, modern aesthetics, and lasting comfort.','Black','Premium Grade','KintoHome',NULL,NULL,NULL,NULL,NULL,NULL,NULL,12.00,'2026-12-29 09:47:59','2027-01-13 09:47:59',54.00,'USD',22,'https://images.unsplash.com/photo-1514432324607-a09d9b4aefdd?auto=format&fit=crop&w=800&q=80',1,3,'2026-12-30 09:47:59','2026-12-30 09:47:59'),(78,'Linen Throw Blanket','HOME-0C6E2E','Thoughtfully crafted Linen Throw Blanket by Hearth. Designed for everyday reliability, modern aesthetics, and lasting comfort.','White','Premium Grade','Hearth',NULL,NULL,NULL,NULL,NULL,NULL,NULL,0.00,NULL,NULL,64.99,'USD',35,'https://images.unsplash.com/photo-1555041469-a586c61ea9bc?auto=format&fit=crop&w=800&q=80',1,3,'2026-12-30 09:47:59','2026-12-30 09:47:59'),(79,'Insulated Steel Water Bottle 1L','SPOR-F0EB89','Thoughtfully crafted Insulated Steel Water Bottle 1L by PeakHydrate. Designed for everyday reliability, modern aesthetics, and lasting comfort.','Black','Premium Grade','PeakHydrate',NULL,NULL,NULL,NULL,NULL,NULL,NULL,0.00,NULL,NULL,29.99,'USD',60,'https://images.unsplash.com/photo-1602143407151-7111542de6e8?auto=format&fit=crop&w=800&q=80',1,4,'2026-12-30 09:47:59','2026-12-30 09:47:59'),(80,'Adjustable Resistance Bands Set','SPOR-21A48E','Thoughtfully crafted Adjustable Resistance Bands Set by FlexPro. Designed for everyday reliability, modern aesthetics, and lasting comfort.','White','Premium Grade','FlexPro',NULL,NULL,NULL,NULL,NULL,NULL,NULL,15.00,'2026-12-29 09:47:59','2027-01-13 09:47:59',34.50,'USD',45,'https://images.unsplash.com/photo-1517836357463-d25dfeac3438?auto=format&fit=crop&w=800&q=80',1,4,'2026-12-30 09:47:59','2026-12-30 09:47:59'),(81,'Vitamin C Brightening Serum','BEAU-6B58A6','Thoughtfully crafted Vitamin C Brightening Serum by Lumiere. Designed for everyday reliability, modern aesthetics, and lasting comfort.','Black','Premium Grade','Lumiere',NULL,NULL,NULL,NULL,NULL,NULL,NULL,10.00,'2026-12-29 09:47:59','2027-01-13 09:47:59',38.00,'USD',50,'https://images.unsplash.com/photo-1620916566398-39f1143ab7be?auto=format&fit=crop&w=800&q=80',1,5,'2026-12-30 09:47:59','2026-12-30 09:47:59'),(82,'Botanical Facial Mist','BEAU-B982BC','Thoughtfully crafted Botanical Facial Mist by PureDew. Designed for everyday reliability, modern aesthetics, and lasting comfort.','White','Premium Grade','PureDew',NULL,NULL,NULL,NULL,NULL,NULL,NULL,0.00,NULL,NULL,24.99,'USD',40,'https://images.unsplash.com/photo-1556228578-0d85b1a4d571?auto=format&fit=crop&w=800&q=80',1,5,'2026-12-30 09:47:59','2026-12-30 09:47:59'),(83,'Design Systems Handbook','BOOK-A39E22','Thoughtfully crafted Design Systems Handbook by StudioPress. Designed for everyday reliability, modern aesthetics, and lasting comfort.','Black','Premium Grade','StudioPress',NULL,NULL,NULL,NULL,NULL,NULL,NULL,0.00,NULL,NULL,42.00,'USD',30,'https://images.unsplash.com/photo-1544716278-ca5e3f4abd8c?auto=format&fit=crop&w=800&q=80',1,6,'2026-12-30 09:47:59','2026-12-30 09:47:59'),(84,'Vinyl Record Storage Crate','BOOK-AEFD2C','Thoughtfully crafted Vinyl Record Storage Crate by MonoSound. Designed for everyday reliability, modern aesthetics, and lasting comfort.','White','Premium Grade','MonoSound',NULL,NULL,NULL,NULL,NULL,NULL,NULL,20.00,'2026-12-29 09:47:59','2027-01-13 09:47:59',59.99,'USD',20,'https://images.unsplash.com/photo-1483412033650-1015ddeb83d1?auto=format&fit=crop&w=800&q=80',1,6,'2026-12-30 09:47:59','2026-12-30 09:47:59'),(85,'Cast Iron Skillet 12-Inch','KITC-BF874B','Thoughtfully crafted Cast Iron Skillet 12-Inch by ChefCraft. Designed for everyday reliability, modern aesthetics, and lasting comfort.','Black','Premium Grade','ChefCraft',NULL,NULL,NULL,NULL,NULL,NULL,NULL,10.00,'2026-12-29 09:47:59','2027-01-13 09:47:59',68.00,'USD',28,'https://images.unsplash.com/photo-1556910103-1c02745aae4d?auto=format&fit=crop&w=800&q=80',1,7,'2026-12-30 09:47:59','2026-12-30 09:47:59'),(86,'Digital Espresso Scale','KITC-D5827A','Thoughtfully crafted Digital Espresso Scale by BrewLab. Designed for everyday reliability, modern aesthetics, and lasting comfort.','White','Premium Grade','BrewLab',NULL,NULL,NULL,NULL,NULL,NULL,NULL,0.00,NULL,NULL,45.00,'USD',35,'https://images.unsplash.com/photo-1495474472287-4d71bcdd2085?auto=format&fit=crop&w=800&q=80',1,7,'2026-12-30 09:47:59','2026-12-30 09:47:59'),(87,'Bamboo Cutting Board Set','KITC-C43604','Thoughtfully crafted Bamboo Cutting Board Set by GreenGrain. Designed for everyday reliability, modern aesthetics, and lasting comfort.','Emerald','Premium Grade','GreenGrain',NULL,NULL,NULL,NULL,NULL,NULL,NULL,15.00,'2026-12-29 09:47:59','2027-01-13 09:47:59',36.99,'USD',42,'https://images.unsplash.com/photo-1590794056226-79ef3a8147e1?auto=format&fit=crop&w=800&q=80',1,7,'2026-12-30 09:47:59','2026-12-30 09:47:59'),(88,'Stainless Chef Knife 8-Inch','KITC-192739','Thoughtfully crafted Stainless Chef Knife 8-Inch by BladeWorks. Designed for everyday reliability, modern aesthetics, and lasting comfort.','Natural','Premium Grade','BladeWorks',NULL,NULL,NULL,NULL,NULL,NULL,NULL,0.00,NULL,NULL,89.00,'USD',20,'https://images.unsplash.com/photo-1593618998160-e34014e67546?auto=format&fit=crop&w=800&q=80',1,7,'2026-12-30 09:47:59','2026-12-30 09:47:59'),(89,'Matte Ceramic Dinnerware Set','KITC-D23A4E','Thoughtfully crafted Matte Ceramic Dinnerware Set by ClayTable. Designed for everyday reliability, modern aesthetics, and lasting comfort.','Slate','Premium Grade','ClayTable',NULL,NULL,NULL,NULL,NULL,NULL,NULL,12.00,'2026-12-29 09:47:59','2027-01-13 09:47:59',119.00,'USD',15,'https://images.unsplash.com/photo-1610701596007-11502861dcfa?auto=format&fit=crop&w=800&q=80',1,7,'2026-12-30 09:47:59','2026-12-30 09:47:59'),(90,'Electric Gooseneck Kettle','KITC-76C22E','Thoughtfully crafted Electric Gooseneck Kettle by BrewLab. Designed for everyday reliability, modern aesthetics, and lasting comfort.','Black','Premium Grade','BrewLab',NULL,NULL,NULL,NULL,NULL,NULL,NULL,0.00,NULL,NULL,74.50,'USD',24,'https://images.unsplash.com/photo-1571934811356-5cc061b6821f?auto=format&fit=crop&w=800&q=80',1,7,'2026-12-30 09:47:59','2026-12-30 09:47:59'),(91,'Glass Meal Prep Containers (6pk)','KITC-4D47ED','Thoughtfully crafted Glass Meal Prep Containers (6pk) by FreshKeep. Designed for everyday reliability, modern aesthetics, and lasting comfort.','White','Premium Grade','FreshKeep',NULL,NULL,NULL,NULL,NULL,NULL,NULL,0.00,NULL,NULL,39.99,'USD',50,'https://images.unsplash.com/photo-1584990347449-a40a9c0f4d57?auto=format&fit=crop&w=800&q=80',1,7,'2026-12-30 09:47:59','2026-12-30 09:47:59'),(92,'Silicone Utensil Set (10pc)','KITC-D33947','Thoughtfully crafted Silicone Utensil Set (10pc) by ChefCraft. Designed for everyday reliability, modern aesthetics, and lasting comfort.','Emerald','Premium Grade','ChefCraft',NULL,NULL,NULL,NULL,NULL,NULL,NULL,10.00,'2026-12-29 09:47:59','2027-01-13 09:47:59',28.99,'USD',55,'https://images.unsplash.com/photo-1556909114-f6e7ad7d3136?auto=format&fit=crop&w=800&q=80',1,7,'2026-12-30 09:47:59','2026-12-30 09:47:59'),(93,'French Press Coffee Maker 1L','KITC-7F6545','Thoughtfully crafted French Press Coffee Maker 1L by KintoHome. Designed for everyday reliability, modern aesthetics, and lasting comfort.','Natural','Premium Grade','KintoHome',NULL,NULL,NULL,NULL,NULL,NULL,NULL,0.00,NULL,NULL,42.50,'USD',33,'https://images.unsplash.com/photo-1544787219-7f47ccb76574?auto=format&fit=crop&w=800&q=80',1,7,'2026-12-30 09:47:59','2026-12-30 09:47:59'),(94,'Marble Mortar and Pestle','KITC-4A70E2','Thoughtfully crafted Marble Mortar and Pestle by StoneKitchen. Designed for everyday reliability, modern aesthetics, and lasting comfort.','Slate','Premium Grade','StoneKitchen',NULL,NULL,NULL,NULL,NULL,NULL,NULL,0.00,NULL,NULL,34.00,'USD',26,'https://images.unsplash.com/photo-1507048331197-7d4ac70811cf?auto=format&fit=crop&w=800&q=80',1,7,'2026-12-30 09:47:59','2026-12-30 09:47:59'),(95,'Airtight Glass Spice Jars (12pk)','KITC-87DA7B','Thoughtfully crafted Airtight Glass Spice Jars (12pk) by PantryCo. Designed for everyday reliability, modern aesthetics, and lasting comfort.','Black','Premium Grade','PantryCo',NULL,NULL,NULL,NULL,NULL,NULL,NULL,20.00,'2026-12-29 09:47:59','2027-01-13 09:47:59',32.99,'USD',44,'https://images.unsplash.com/photo-1532336414038-cf19250c5757?auto=format&fit=crop&w=800&q=80',1,7,'2026-12-30 09:47:59','2026-12-30 09:47:59'),(96,'Non-Stick Waffle Maker','KITC-D79569','Thoughtfully crafted Non-Stick Waffle Maker by MorningJoy. Designed for everyday reliability, modern aesthetics, and lasting comfort.','White','Premium Grade','MorningJoy',NULL,NULL,NULL,NULL,NULL,NULL,NULL,0.00,NULL,NULL,49.99,'USD',19,'https://images.unsplash.com/photo-1562376552-0d160a2f238d?auto=format&fit=crop&w=800&q=80',1,7,'2026-12-30 09:47:59','2026-12-30 09:47:59'),(97,'Insulated Double-Wall Mugs (4pk)','KITC-7543CB','Thoughtfully crafted Insulated Double-Wall Mugs (4pk) by BrewLab. Designed for everyday reliability, modern aesthetics, and lasting comfort.','Emerald','Premium Grade','BrewLab',NULL,NULL,NULL,NULL,NULL,NULL,NULL,0.00,NULL,NULL,37.50,'USD',48,'https://images.unsplash.com/photo-1517256064527-09c73fc73e38?auto=format&fit=crop&w=800&q=80',1,7,'2026-12-30 09:47:59','2026-12-30 09:47:59'),(98,'Linen Table Runner','KITC-1CB0F7','Thoughtfully crafted Linen Table Runner by Hearth. Designed for everyday reliability, modern aesthetics, and lasting comfort.','Natural','Premium Grade','Hearth',NULL,NULL,NULL,NULL,NULL,NULL,NULL,10.00,'2026-12-29 09:47:59','2027-01-13 09:47:59',27.00,'USD',38,'https://images.unsplash.com/photo-1513519245088-0e12902e5a38?auto=format&fit=crop&w=800&q=80',1,7,'2026-12-30 09:47:59','2026-12-30 09:47:59'),(99,'Wooden Strategy Chess Set','TOYS-878D44','Thoughtfully crafted Wooden Strategy Chess Set by GrandMaster. Designed for everyday reliability, modern aesthetics, and lasting comfort.','Black','Premium Grade','GrandMaster',NULL,NULL,NULL,NULL,NULL,NULL,NULL,10.00,'2026-12-29 09:47:59','2027-01-13 09:47:59',64.99,'USD',25,'https://images.unsplash.com/photo-1529699211952-734e80c4d42b?auto=format&fit=crop&w=800&q=80',1,8,'2026-12-30 09:47:59','2026-12-30 09:47:59'),(100,'1000-Piece Landscape Puzzle','TOYS-C92D2A','Thoughtfully crafted 1000-Piece Landscape Puzzle by PieceByPiece. Designed for everyday reliability, modern aesthetics, and lasting comfort.','White','Premium Grade','PieceByPiece',NULL,NULL,NULL,NULL,NULL,NULL,NULL,0.00,NULL,NULL,22.99,'USD',60,'https://images.unsplash.com/photo-1611996575749-79a3a250f948?auto=format&fit=crop&w=800&q=80',1,8,'2026-12-30 09:47:59','2026-12-30 09:47:59'),(101,'Architecture Building Blocks','TOYS-E43CB0','Thoughtfully crafted Architecture Building Blocks by BlockCraft. Designed for everyday reliability, modern aesthetics, and lasting comfort.','Emerald','Premium Grade','BlockCraft',NULL,NULL,NULL,NULL,NULL,NULL,NULL,15.00,'2026-12-29 09:47:59','2027-01-13 09:47:59',79.00,'USD',18,'https://images.unsplash.com/photo-1587654780291-39c9404d746b?auto=format&fit=crop&w=800&q=80',1,8,'2026-12-30 09:47:59','2026-12-30 09:47:59'),(102,'Classic Tabletop Board Game','TOYS-0E3FF6','Thoughtfully crafted Classic Tabletop Board Game by PlayNight. Designed for everyday reliability, modern aesthetics, and lasting comfort.','Natural','Premium Grade','PlayNight',NULL,NULL,NULL,NULL,NULL,NULL,NULL,0.00,NULL,NULL,44.99,'USD',30,'https://images.unsplash.com/photo-1610890716171-6b1bb98ffd09?auto=format&fit=crop&w=800&q=80',1,8,'2026-12-30 09:47:59','2026-12-30 09:47:59'),(103,'Remote Control Stunt Car','TOYS-8FE7C5','Thoughtfully crafted Remote Control Stunt Car by TurboToy. Designed for everyday reliability, modern aesthetics, and lasting comfort.','Slate','Premium Grade','TurboToy',NULL,NULL,NULL,NULL,NULL,NULL,NULL,0.00,NULL,NULL,52.00,'USD',22,'https://images.unsplash.com/photo-1594787318286-3d835c1d207f?auto=format&fit=crop&w=800&q=80',1,8,'2026-12-30 09:47:59','2026-12-30 09:47:59'),(104,'STEM Robotics Starter Kit','TOYS-2F9D67','Thoughtfully crafted STEM Robotics Starter Kit by SparkLab. Designed for everyday reliability, modern aesthetics, and lasting comfort.','Black','Premium Grade','SparkLab',NULL,NULL,NULL,NULL,NULL,NULL,NULL,12.00,'2026-12-29 09:47:59','2027-01-13 09:47:59',95.00,'USD',16,'https://images.unsplash.com/photo-1535378917042-10a22c95931a?auto=format&fit=crop&w=800&q=80',1,8,'2026-12-30 09:47:59','2026-12-30 09:47:59'),(105,'Magnetic Tile Builder (80pc)','TOYS-A2F754','Thoughtfully crafted Magnetic Tile Builder (80pc) by MagPlay. Designed for everyday reliability, modern aesthetics, and lasting comfort.','White','Premium Grade','MagPlay',NULL,NULL,NULL,NULL,NULL,NULL,NULL,0.00,NULL,NULL,58.00,'USD',27,'https://images.unsplash.com/photo-1515488042361-ee00e0ddd4e4?auto=format&fit=crop&w=800&q=80',1,8,'2026-12-30 09:47:59','2026-12-30 09:47:59'),(106,'Plush Bear Companion','TOYS-05BF5A','Thoughtfully crafted Plush Bear Companion by SoftPals. Designed for everyday reliability, modern aesthetics, and lasting comfort.','Emerald','Premium Grade','SoftPals',NULL,NULL,NULL,NULL,NULL,NULL,NULL,0.00,NULL,NULL,29.50,'USD',40,'https://images.unsplash.com/photo-1559454403-b8fb88521f11?auto=format&fit=crop&w=800&q=80',1,8,'2026-12-30 09:47:59','2026-12-30 09:47:59'),(107,'Acrylic Paint Craft Studio','TOYS-3E4F9E','Thoughtfully crafted Acrylic Paint Craft Studio by ArtBox. Designed for everyday reliability, modern aesthetics, and lasting comfort.','Natural','Premium Grade','ArtBox',NULL,NULL,NULL,NULL,NULL,NULL,NULL,10.00,'2026-12-29 09:47:59','2027-01-13 09:47:59',34.99,'USD',35,'https://images.unsplash.com/photo-1513364776144-60967b0f800f?auto=format&fit=crop&w=800&q=80',1,8,'2026-12-30 09:47:59','2026-12-30 09:47:59'),(108,'Family Trivia Card Deck','TOYS-DA9A2E','Thoughtfully crafted Family Trivia Card Deck by PlayNight. Designed for everyday reliability, modern aesthetics, and lasting comfort.','Slate','Premium Grade','PlayNight',NULL,NULL,NULL,NULL,NULL,NULL,NULL,0.00,NULL,NULL,18.99,'USD',75,'https://images.unsplash.com/photo-1585504198199-20277593b94f?auto=format&fit=crop&w=800&q=80',1,8,'2026-12-30 09:47:59','2026-12-30 09:47:59'),(109,'Mini Wooden Bowling Set','TOYS-929227','Thoughtfully crafted Mini Wooden Bowling Set by NordicPlay. Designed for everyday reliability, modern aesthetics, and lasting comfort.','Black','Premium Grade','NordicPlay',NULL,NULL,NULL,NULL,NULL,NULL,NULL,0.00,NULL,NULL,39.00,'USD',20,'https://images.unsplash.com/photo-1566576912321-d58ddd7a6088?auto=format&fit=crop&w=800&q=80',1,8,'2026-12-30 09:47:59','2026-12-30 09:47:59'),(110,'Die-Cast Vintage Car Set','TOYS-80C5DD','Thoughtfully crafted Die-Cast Vintage Car Set by MiniAuto. Designed for everyday reliability, modern aesthetics, and lasting comfort.','White','Premium Grade','MiniAuto',NULL,NULL,NULL,NULL,NULL,NULL,NULL,15.00,'2026-12-29 09:47:59','2027-01-13 09:47:59',46.50,'USD',28,'https://images.unsplash.com/photo-1581235720704-06d3acfcb36f?auto=format&fit=crop&w=800&q=80',1,8,'2026-12-30 09:47:59','2026-12-30 09:47:59'),(111,'Acoustic Ukulele Beginner Pack','TOYS-2EFB57','Thoughtfully crafted Acoustic Ukulele Beginner Pack by MelodyKids. Designed for everyday reliability, modern aesthetics, and lasting comfort.','Emerald','Premium Grade','MelodyKids',NULL,NULL,NULL,NULL,NULL,NULL,NULL,0.00,NULL,NULL,69.00,'USD',19,'https://images.unsplash.com/photo-1510915361894-db8b60106cb1?auto=format&fit=crop&w=800&q=80',1,8,'2026-12-30 09:47:59','2026-12-30 09:47:59'),(112,'Outdoor Ring Toss Game','TOYS-705F3B','Thoughtfully crafted Outdoor Ring Toss Game by YardFun. Designed for everyday reliability, modern aesthetics, and lasting comfort.','Natural','Premium Grade','YardFun',NULL,NULL,NULL,NULL,NULL,NULL,NULL,0.00,NULL,NULL,31.99,'USD',32,'https://images.unsplash.com/photo-1596461404969-9ae70f2830c1?auto=format&fit=crop&w=800&q=80',1,8,'2026-12-30 09:47:59','2026-12-30 09:47:59'),(113,'Ergonomic Mesh Office Chair','OFFI-75F9BC','Thoughtfully crafted Ergonomic Mesh Office Chair by ErgoSeat. Designed for everyday reliability, modern aesthetics, and lasting comfort.','Black','Premium Grade','ErgoSeat',NULL,NULL,NULL,NULL,NULL,NULL,NULL,15.00,'2026-12-29 09:47:59','2027-01-13 09:47:59',249.00,'USD',14,'https://images.unsplash.com/photo-1580480055273-228ff5388ef8?auto=format&fit=crop&w=800&q=80',1,9,'2026-12-30 09:47:59','2026-12-30 09:47:59'),(114,'Aluminum Monitor Riser Stand','OFFI-94FEC1','Thoughtfully crafted Aluminum Monitor Riser Stand by DeskLab. Designed for everyday reliability, modern aesthetics, and lasting comfort.','White','Premium Grade','DeskLab',NULL,NULL,NULL,NULL,NULL,NULL,NULL,0.00,NULL,NULL,59.00,'USD',30,'https://images.unsplash.com/photo-1527864550417-7fd91fc51a46?auto=format&fit=crop&w=800&q=80',1,9,'2026-12-30 09:47:59','2026-12-30 09:47:59'),(115,'Hardcover Dotted Journal A5','OFFI-9183EA','Thoughtfully crafted Hardcover Dotted Journal A5 by PaperCraft. Designed for everyday reliability, modern aesthetics, and lasting comfort.','Emerald','Premium Grade','PaperCraft',NULL,NULL,NULL,NULL,NULL,NULL,NULL,0.00,NULL,NULL,19.99,'USD',80,'https://images.unsplash.com/photo-1531346878377-a5be20888e57?auto=format&fit=crop&w=800&q=80',1,9,'2026-12-30 09:47:59','2026-12-30 09:47:59'),(116,'LED Architect Desk Lamp','OFFI-D1B370','Thoughtfully crafted LED Architect Desk Lamp by LumenDesk. Designed for everyday reliability, modern aesthetics, and lasting comfort.','Natural','Premium Grade','LumenDesk',NULL,NULL,NULL,NULL,NULL,NULL,NULL,10.00,'2026-12-29 09:47:59','2027-01-13 09:47:59',64.50,'USD',26,'https://images.unsplash.com/photo-1507473885765-e6ed057f782c?auto=format&fit=crop&w=800&q=80',1,9,'2026-12-30 09:47:59','2026-12-30 09:47:59'),(117,'Wool Felt Desk Mat XL','OFFI-962E70','Thoughtfully crafted Wool Felt Desk Mat XL by DeskLab. Designed for everyday reliability, modern aesthetics, and lasting comfort.','Slate','Premium Grade','DeskLab',NULL,NULL,NULL,NULL,NULL,NULL,NULL,0.00,NULL,NULL,34.00,'USD',50,'https://images.unsplash.com/photo-1593062096033-9a26b09da705?auto=format&fit=crop&w=800&q=80',1,9,'2026-12-30 09:47:59','2026-12-30 09:47:59'),(118,'Fountain Pen Gift Set','OFFI-6082FB','Thoughtfully crafted Fountain Pen Gift Set by Inkwell. Designed for everyday reliability, modern aesthetics, and lasting comfort.','Black','Premium Grade','Inkwell',NULL,NULL,NULL,NULL,NULL,NULL,NULL,0.00,NULL,NULL,48.00,'USD',35,'https://images.unsplash.com/photo-1583485088034-697b5bc54ccd?auto=format&fit=crop&w=800&q=80',1,9,'2026-12-30 09:47:59','2026-12-30 09:47:59'),(119,'Walnut Pen & Phone Organizer','OFFI-A45209','Thoughtfully crafted Walnut Pen & Phone Organizer by WoodWorks. Designed for everyday reliability, modern aesthetics, and lasting comfort.','White','Premium Grade','WoodWorks',NULL,NULL,NULL,NULL,NULL,NULL,NULL,12.00,'2026-12-29 09:47:59','2027-01-13 09:47:59',42.99,'USD',28,'https://images.unsplash.com/photo-1586281380349-632531db7ed4?auto=format&fit=crop&w=800&q=80',1,9,'2026-12-30 09:47:59','2026-12-30 09:47:59'),(120,'Wireless Vertical Mouse','OFFI-023D1C','Thoughtfully crafted Wireless Vertical Mouse by ErgoTech. Designed for everyday reliability, modern aesthetics, and lasting comfort.','Emerald','Premium Grade','ErgoTech',NULL,NULL,NULL,NULL,NULL,NULL,NULL,0.00,NULL,NULL,54.99,'USD',32,'https://images.unsplash.com/photo-1527814050087-3793815479db?auto=format&fit=crop&w=800&q=80',1,9,'2026-12-30 09:47:59','2026-12-30 09:47:59'),(121,'Magnetic Glass Whiteboard','OFFI-F285E1','Thoughtfully crafted Magnetic Glass Whiteboard by ClearBoard. Designed for everyday reliability, modern aesthetics, and lasting comfort.','Natural','Premium Grade','ClearBoard',NULL,NULL,NULL,NULL,NULL,NULL,NULL,0.00,NULL,NULL,72.00,'USD',17,'https://images.unsplash.com/photo-1517842645767-c639042777db?auto=format&fit=crop&w=800&q=80',1,9,'2026-12-30 09:47:59','2026-12-30 09:47:59'),(122,'Noise-Isolating Desk Partition','OFFI-CB9C4D','Thoughtfully crafted Noise-Isolating Desk Partition by FocusZone. Designed for everyday reliability, modern aesthetics, and lasting comfort.','Slate','Premium Grade','FocusZone',NULL,NULL,NULL,NULL,NULL,NULL,NULL,20.00,'2026-12-29 09:47:59','2027-01-13 09:47:59',89.00,'USD',12,'https://images.unsplash.com/photo-1497366216548-37526070297c?auto=format&fit=crop&w=800&q=80',1,9,'2026-12-30 09:47:59','2026-12-30 09:47:59'),(123,'USB-C 7-in-1 Hub Adapter','OFFI-070A7B','Thoughtfully crafted USB-C 7-in-1 Hub Adapter by PortPro. Designed for everyday reliability, modern aesthetics, and lasting comfort.','Black','Premium Grade','PortPro',NULL,NULL,NULL,NULL,NULL,NULL,NULL,0.00,NULL,NULL,49.50,'USD',45,'https://images.unsplash.com/photo-1625842268584-8f3296236761?auto=format&fit=crop&w=800&q=80',1,9,'2026-12-30 09:47:59','2026-12-30 09:47:59'),(124,'Archival Gel Pens (12pk)','OFFI-2977EE','Thoughtfully crafted Archival Gel Pens (12pk) by Inkwell. Designed for everyday reliability, modern aesthetics, and lasting comfort.','White','Premium Grade','Inkwell',NULL,NULL,NULL,NULL,NULL,NULL,NULL,0.00,NULL,NULL,16.50,'USD',89,'https://images.unsplash.com/photo-1513542789411-b6a5d4f31634?auto=format&fit=crop&w=800&q=80',1,9,'2026-12-30 09:47:59','2026-12-31 05:47:12'),(125,'Minimalist Weekly Desk Planner','OFFI-D36A98','Thoughtfully crafted Minimalist Weekly Desk Planner by PaperCraft. Designed for everyday reliability, modern aesthetics, and lasting comfort.','Emerald','Premium Grade','PaperCraft',NULL,NULL,NULL,NULL,NULL,NULL,NULL,10.00,'2026-12-29 09:47:59','2027-01-13 09:47:59',15.99,'USD',70,'https://images.unsplash.com/photo-1506784983877-45594efa4cbe?auto=format&fit=crop&w=800&q=80',1,9,'2026-12-30 09:47:59','2026-12-30 09:47:59'),(126,'Adjustable Laptop Stand','OFFI-D84184','Thoughtfully crafted Adjustable Laptop Stand by DeskLab. Designed for everyday reliability, modern aesthetics, and lasting comfort.','Natural','Premium Grade','DeskLab',NULL,NULL,NULL,NULL,NULL,NULL,NULL,0.00,NULL,NULL,39.99,'USD',39,'https://images.unsplash.com/photo-1519389950473-47ba0277781c?auto=format&fit=crop&w=800&q=80',1,9,'2026-12-30 09:47:59','2026-12-31 05:36:44');
/*!40000 ALTER TABLE `products` ENABLE KEYS */;
UNLOCK TABLES;

--
-- Table structure for table `reviews`
--

DROP TABLE IF EXISTS `reviews`;
/*!40101 SET @saved_cs_client     = @@character_set_client */;
/*!50503 SET character_set_client = utf8mb4 */;
CREATE TABLE `reviews` (
  `id` bigint unsigned NOT NULL AUTO_INCREMENT,
  `product_id` bigint unsigned NOT NULL,
  `user_id` bigint unsigned NOT NULL,
  `rating` tinyint unsigned NOT NULL,
  `title` varchar(255) COLLATE utf8mb4_unicode_ci DEFAULT NULL,
  `body` text COLLATE utf8mb4_unicode_ci NOT NULL,
  `created_at` timestamp NULL DEFAULT NULL,
  `updated_at` timestamp NULL DEFAULT NULL,
  PRIMARY KEY (`id`),
  UNIQUE KEY `reviews_product_id_user_id_unique` (`product_id`,`user_id`),
  KEY `reviews_user_id_foreign` (`user_id`),
  CONSTRAINT `reviews_product_id_foreign` FOREIGN KEY (`product_id`) REFERENCES `products` (`id`) ON DELETE CASCADE,
  CONSTRAINT `reviews_user_id_foreign` FOREIGN KEY (`user_id`) REFERENCES `users` (`id`) ON DELETE CASCADE
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;
/*!40101 SET character_set_client = @saved_cs_client */;

--
-- Dumping data for table `reviews`
--

LOCK TABLES `reviews` WRITE;
/*!40000 ALTER TABLE `reviews` DISABLE KEYS */;
/*!40000 ALTER TABLE `reviews` ENABLE KEYS */;
UNLOCK TABLES;

--
-- Table structure for table `role_permissions`
--

DROP TABLE IF EXISTS `role_permissions`;
/*!40101 SET @saved_cs_client     = @@character_set_client */;
/*!50503 SET character_set_client = utf8mb4 */;
CREATE TABLE `role_permissions` (
  `role_id` bigint unsigned NOT NULL,
  `permission_id` bigint unsigned NOT NULL,
  `granted_at` datetime NOT NULL DEFAULT CURRENT_TIMESTAMP,
  PRIMARY KEY (`role_id`,`permission_id`),
  KEY `role_permissions_permission_id_foreign` (`permission_id`),
  CONSTRAINT `role_permissions_permission_id_foreign` FOREIGN KEY (`permission_id`) REFERENCES `permissions` (`id`) ON DELETE CASCADE,
  CONSTRAINT `role_permissions_role_id_foreign` FOREIGN KEY (`role_id`) REFERENCES `roles` (`id`) ON DELETE CASCADE
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;
/*!40101 SET character_set_client = @saved_cs_client */;

--
-- Dumping data for table `role_permissions`
--

LOCK TABLES `role_permissions` WRITE;
/*!40000 ALTER TABLE `role_permissions` DISABLE KEYS */;
INSERT INTO `role_permissions` VALUES (1,1,'2026-12-30 12:08:07'),(1,2,'2026-12-30 12:08:07'),(1,3,'2026-12-30 12:08:07'),(1,4,'2026-12-30 12:08:07'),(1,5,'2026-12-30 12:08:07'),(1,6,'2026-12-30 12:08:07'),(2,5,'2026-12-30 12:08:07'),(2,6,'2026-12-30 12:08:07');
/*!40000 ALTER TABLE `role_permissions` ENABLE KEYS */;
UNLOCK TABLES;

--
-- Table structure for table `roles`
--

DROP TABLE IF EXISTS `roles`;
/*!40101 SET @saved_cs_client     = @@character_set_client */;
/*!50503 SET character_set_client = utf8mb4 */;
CREATE TABLE `roles` (
  `id` bigint unsigned NOT NULL AUTO_INCREMENT,
  `name` varchar(64) COLLATE utf8mb4_unicode_ci NOT NULL,
  `description` varchar(255) COLLATE utf8mb4_unicode_ci DEFAULT NULL,
  PRIMARY KEY (`id`),
  UNIQUE KEY `roles_name_unique` (`name`)
) ENGINE=InnoDB AUTO_INCREMENT=3 DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;
/*!40101 SET character_set_client = @saved_cs_client */;

--
-- Dumping data for table `roles`
--

LOCK TABLES `roles` WRITE;
/*!40000 ALTER TABLE `roles` DISABLE KEYS */;
INSERT INTO `roles` VALUES (1,'admin','Administrator with full access'),(2,'customer','Regular customer');
/*!40000 ALTER TABLE `roles` ENABLE KEYS */;
UNLOCK TABLES;

--
-- Table structure for table `sessions`
--

DROP TABLE IF EXISTS `sessions`;
/*!40101 SET @saved_cs_client     = @@character_set_client */;
/*!50503 SET character_set_client = utf8mb4 */;
CREATE TABLE `sessions` (
  `id` varchar(255) COLLATE utf8mb4_unicode_ci NOT NULL,
  `user_id` bigint unsigned DEFAULT NULL,
  `ip_address` varchar(45) COLLATE utf8mb4_unicode_ci DEFAULT NULL,
  `user_agent` text COLLATE utf8mb4_unicode_ci,
  `payload` longtext COLLATE utf8mb4_unicode_ci NOT NULL,
  `last_activity` int NOT NULL,
  PRIMARY KEY (`id`),
  KEY `sessions_user_id_index` (`user_id`),
  KEY `sessions_last_activity_index` (`last_activity`)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;
/*!40101 SET character_set_client = @saved_cs_client */;

--
-- Dumping data for table `sessions`
--

LOCK TABLES `sessions` WRITE;
/*!40000 ALTER TABLE `sessions` DISABLE KEYS */;
INSERT INTO `sessions` VALUES ('HQxtEHWEGyJSn9eYwvlRLWIPNqfVLDAw25MyJW1f',NULL,'127.0.0.1','Mozilla/5.0 (X11; Linux x86_64; rv:162.0) Gecko/20100101 Firefox/162.0','YTozOntzOjY6Il90b2tlbiI7czo0MDoiMEJobndjNW1VN2s4NU1ONGdtbWJGenVxeE52d3U5ZnZ0Y0NGemszSyI7czo5OiJfcHJldmlvdXMiO2E6Mjp7czozOiJ1cmwiO3M6MjE6Imh0dHA6Ly8xMjcuMC4wLjE6ODAwMSI7czo1OiJyb3V0ZSI7Tjt9czo2OiJfZmxhc2giO2E6Mjp7czozOiJvbGQiO2E6MDp7fXM6MzoibmV3IjthOjA6e319fQ==',1798696385);
/*!40000 ALTER TABLE `sessions` ENABLE KEYS */;
UNLOCK TABLES;

--
-- Table structure for table `shipment_events`
--

DROP TABLE IF EXISTS `shipment_events`;
/*!40101 SET @saved_cs_client     = @@character_set_client */;
/*!50503 SET character_set_client = utf8mb4 */;
CREATE TABLE `shipment_events` (
  `id` bigint unsigned NOT NULL AUTO_INCREMENT,
  `shipment_id` bigint unsigned NOT NULL,
  `status` enum('CREATED','IN_TRANSIT','OUT_FOR_DELIVERY','DELIVERED','CANCELLED') COLLATE utf8mb4_unicode_ci NOT NULL,
  `event_time` datetime NOT NULL DEFAULT CURRENT_TIMESTAMP,
  `note` varchar(255) COLLATE utf8mb4_unicode_ci DEFAULT NULL,
  `raw_payload` json DEFAULT NULL,
  PRIMARY KEY (`id`),
  KEY `idx_shipment_events` (`shipment_id`,`event_time`),
  CONSTRAINT `shipment_events_shipment_id_foreign` FOREIGN KEY (`shipment_id`) REFERENCES `shipments` (`id`) ON DELETE CASCADE
) ENGINE=InnoDB AUTO_INCREMENT=6 DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;
/*!40101 SET character_set_client = @saved_cs_client */;

--
-- Dumping data for table `shipment_events`
--

LOCK TABLES `shipment_events` WRITE;
/*!40000 ALTER TABLE `shipment_events` DISABLE KEYS */;
INSERT INTO `shipment_events` VALUES (1,1,'CREATED','2026-12-31 11:36:44','Shipment created',NULL),(2,1,'IN_TRANSIT','2026-12-31 11:43:44','Updated via admin order status',NULL),(3,1,'DELIVERED','2026-12-31 11:44:28','Updated via admin order status',NULL),(4,2,'CREATED','2026-12-31 11:47:12','Shipment created',NULL),(5,2,'DELIVERED','2026-12-31 11:47:30','Updated via admin order status',NULL);
/*!40000 ALTER TABLE `shipment_events` ENABLE KEYS */;
UNLOCK TABLES;

--
-- Table structure for table `shipments`
--

DROP TABLE IF EXISTS `shipments`;
/*!40101 SET @saved_cs_client     = @@character_set_client */;
/*!50503 SET character_set_client = utf8mb4 */;
CREATE TABLE `shipments` (
  `id` bigint unsigned NOT NULL AUTO_INCREMENT,
  `order_id` bigint unsigned NOT NULL,
  `carrier` varchar(100) COLLATE utf8mb4_unicode_ci DEFAULT NULL,
  `tracking_number` varchar(100) COLLATE utf8mb4_unicode_ci NOT NULL,
  `status` enum('CREATED','IN_TRANSIT','OUT_FOR_DELIVERY','DELIVERED','CANCELLED') COLLATE utf8mb4_unicode_ci NOT NULL DEFAULT 'CREATED',
  `created_at` timestamp NULL DEFAULT NULL,
  `updated_at` timestamp NULL DEFAULT NULL,
  PRIMARY KEY (`id`),
  UNIQUE KEY `shipments_tracking_number_unique` (`tracking_number`),
  KEY `shipments_order_id_foreign` (`order_id`),
  CONSTRAINT `shipments_order_id_foreign` FOREIGN KEY (`order_id`) REFERENCES `orders` (`id`) ON DELETE CASCADE
) ENGINE=InnoDB AUTO_INCREMENT=3 DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;
/*!40101 SET character_set_client = @saved_cs_client */;

--
-- Dumping data for table `shipments`
--

LOCK TABLES `shipments` WRITE;
/*!40000 ALTER TABLE `shipments` DISABLE KEYS */;
INSERT INTO `shipments` VALUES (1,1,NULL,'TRK-1-9515A8B0','DELIVERED','2026-12-31 05:36:44','2026-12-31 05:44:28'),(2,2,NULL,'TRK-2-FE02B6B5','DELIVERED','2026-12-31 05:47:12','2026-12-31 05:47:30');
/*!40000 ALTER TABLE `shipments` ENABLE KEYS */;
UNLOCK TABLES;

--
-- Table structure for table `translations`
--

DROP TABLE IF EXISTS `translations`;
/*!40101 SET @saved_cs_client     = @@character_set_client */;
/*!50503 SET character_set_client = utf8mb4 */;
CREATE TABLE `translations` (
  `id` bigint unsigned NOT NULL AUTO_INCREMENT,
  `object_type` enum('PRODUCT','CATEGORY','UI') COLLATE utf8mb4_unicode_ci NOT NULL,
  `object_id` bigint unsigned DEFAULT NULL,
  `field_name` varchar(64) COLLATE utf8mb4_unicode_ci DEFAULT NULL,
  `locale` varchar(10) COLLATE utf8mb4_unicode_ci NOT NULL,
  `translated_text` text COLLATE utf8mb4_unicode_ci NOT NULL,
  `created_at` timestamp NOT NULL DEFAULT CURRENT_TIMESTAMP,
  PRIMARY KEY (`id`),
  UNIQUE KEY `uk_translation` (`object_type`,`object_id`,`field_name`,`locale`),
  KEY `idx_translation_locale` (`locale`)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;
/*!40101 SET character_set_client = @saved_cs_client */;

--
-- Dumping data for table `translations`
--

LOCK TABLES `translations` WRITE;
/*!40000 ALTER TABLE `translations` DISABLE KEYS */;
/*!40000 ALTER TABLE `translations` ENABLE KEYS */;
UNLOCK TABLES;

--
-- Table structure for table `user_addresses`
--

DROP TABLE IF EXISTS `user_addresses`;
/*!40101 SET @saved_cs_client     = @@character_set_client */;
/*!50503 SET character_set_client = utf8mb4 */;
CREATE TABLE `user_addresses` (
  `id` bigint unsigned NOT NULL AUTO_INCREMENT,
  `user_id` bigint unsigned NOT NULL,
  `type` varchar(255) COLLATE utf8mb4_unicode_ci NOT NULL DEFAULT 'home',
  `full_name` varchar(255) COLLATE utf8mb4_unicode_ci NOT NULL,
  `phone` varchar(20) COLLATE utf8mb4_unicode_ci NOT NULL,
  `address_line_1` varchar(255) COLLATE utf8mb4_unicode_ci NOT NULL,
  `address_line_2` varchar(255) COLLATE utf8mb4_unicode_ci DEFAULT NULL,
  `city` varchar(255) COLLATE utf8mb4_unicode_ci NOT NULL,
  `state_province` varchar(255) COLLATE utf8mb4_unicode_ci NOT NULL,
  `postal_code` varchar(20) COLLATE utf8mb4_unicode_ci NOT NULL,
  `country` varchar(255) COLLATE utf8mb4_unicode_ci NOT NULL DEFAULT 'US',
  `is_default` tinyint(1) NOT NULL DEFAULT '0',
  `created_at` timestamp NULL DEFAULT NULL,
  `updated_at` timestamp NULL DEFAULT NULL,
  PRIMARY KEY (`id`),
  KEY `user_addresses_user_id_is_default_index` (`user_id`,`is_default`),
  CONSTRAINT `user_addresses_user_id_foreign` FOREIGN KEY (`user_id`) REFERENCES `users` (`id`) ON DELETE CASCADE
) ENGINE=InnoDB AUTO_INCREMENT=2 DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;
/*!40101 SET character_set_client = @saved_cs_client */;

--
-- Dumping data for table `user_addresses`
--

LOCK TABLES `user_addresses` WRITE;
/*!40000 ALTER TABLE `user_addresses` DISABLE KEYS */;
INSERT INTO `user_addresses` VALUES (1,2,'home','Munna','6666364','fgbxdxxgb',NULL,'ghdfgdrfg','fdgsdgsg','54553','US',1,'2026-12-31 05:36:16','2026-12-31 05:36:16');
/*!40000 ALTER TABLE `user_addresses` ENABLE KEYS */;
UNLOCK TABLES;

--
-- Table structure for table `user_roles`
--

DROP TABLE IF EXISTS `user_roles`;
/*!40101 SET @saved_cs_client     = @@character_set_client */;
/*!50503 SET character_set_client = utf8mb4 */;
CREATE TABLE `user_roles` (
  `user_id` bigint unsigned NOT NULL,
  `role_id` bigint unsigned NOT NULL,
  `assigned_at` datetime NOT NULL DEFAULT CURRENT_TIMESTAMP,
  PRIMARY KEY (`user_id`,`role_id`),
  KEY `user_roles_role_id_foreign` (`role_id`),
  CONSTRAINT `user_roles_role_id_foreign` FOREIGN KEY (`role_id`) REFERENCES `roles` (`id`) ON DELETE CASCADE,
  CONSTRAINT `user_roles_user_id_foreign` FOREIGN KEY (`user_id`) REFERENCES `users` (`id`) ON DELETE CASCADE
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;
/*!40101 SET character_set_client = @saved_cs_client */;

--
-- Dumping data for table `user_roles`
--

LOCK TABLES `user_roles` WRITE;
/*!40000 ALTER TABLE `user_roles` DISABLE KEYS */;
INSERT INTO `user_roles` VALUES (1,1,'2026-12-30 12:08:07'),(2,2,'2026-12-30 14:46:36'),(3,2,'2026-12-31 11:33:06');
/*!40000 ALTER TABLE `user_roles` ENABLE KEYS */;
UNLOCK TABLES;

--
-- Table structure for table `users`
--

DROP TABLE IF EXISTS `users`;
/*!40101 SET @saved_cs_client     = @@character_set_client */;
/*!50503 SET character_set_client = utf8mb4 */;
CREATE TABLE `users` (
  `id` bigint unsigned NOT NULL AUTO_INCREMENT,
  `email` varchar(255) COLLATE utf8mb4_unicode_ci NOT NULL,
  `phone` varchar(20) COLLATE utf8mb4_unicode_ci DEFAULT NULL,
  `date_of_birth` date DEFAULT NULL,
  `password_hash` varchar(255) COLLATE utf8mb4_unicode_ci NOT NULL,
  `full_name` varchar(150) COLLATE utf8mb4_unicode_ci NOT NULL,
  `avatar` varchar(255) COLLATE utf8mb4_unicode_ci DEFAULT NULL,
  `is_active` tinyint(1) NOT NULL DEFAULT '1',
  `last_login_at` datetime DEFAULT NULL,
  `created_at` timestamp NULL DEFAULT NULL,
  `updated_at` timestamp NULL DEFAULT NULL,
  PRIMARY KEY (`id`),
  UNIQUE KEY `users_email_unique` (`email`),
  KEY `users_email_index` (`email`)
) ENGINE=InnoDB AUTO_INCREMENT=4 DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;
/*!40101 SET character_set_client = @saved_cs_client */;

--
-- Dumping data for table `users`
--

LOCK TABLES `users` WRITE;
/*!40000 ALTER TABLE `users` DISABLE KEYS */;
INSERT INTO `users` VALUES (1,'admin@shopmart.com',NULL,NULL,'$2y$12$uCCqI1PNiiVYgb.gTVXRJuALaMfvXe.w0s1TyJK5t8QqtyF7SPj6.','Administrator',NULL,1,NULL,'2026-12-30 06:08:07','2026-12-30 06:08:07'),(2,'munnakarim65@gmail.com',NULL,NULL,'$2y$12$.ehXmUwEK/z7dnB/J110BumaRzyjnfX1hlRWq2Y8..FotYJtqvZKe','Munna',NULL,1,NULL,'2026-12-30 08:46:36','2026-12-30 08:46:36'),(3,'mk.oni307@gmail.com',NULL,NULL,'$2y$12$B/rauyoKA1XVZlW4Js9fOu/aQ2FPE7EwnfiaaEcsxa3ckkMRU9EeK','MK Oni',NULL,1,NULL,'2026-12-31 05:33:06','2026-12-31 05:33:06');
/*!40000 ALTER TABLE `users` ENABLE KEYS */;
UNLOCK TABLES;
/*!40103 SET TIME_ZONE=@OLD_TIME_ZONE */;

/*!40101 SET SQL_MODE=@OLD_SQL_MODE */;
/*!40014 SET FOREIGN_KEY_CHECKS=@OLD_FOREIGN_KEY_CHECKS */;
/*!40014 SET UNIQUE_CHECKS=@OLD_UNIQUE_CHECKS */;
/*!40101 SET CHARACTER_SET_CLIENT=@OLD_CHARACTER_SET_CLIENT */;
/*!40101 SET CHARACTER_SET_RESULTS=@OLD_CHARACTER_SET_RESULTS */;
/*!40101 SET COLLATION_CONNECTION=@OLD_COLLATION_CONNECTION */;
/*!40111 SET SQL_NOTES=@OLD_SQL_NOTES */;

-- Dump completed on 2026-12-31 13:49:02
