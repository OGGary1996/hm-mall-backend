-- MySQL dump 10.13  Distrib 8.0.42, for macos15.2 (arm64)
--
-- Host: localhost    Database: hmall-trade
-- ------------------------------------------------------
-- Server version	8.0.42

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
-- Dumping data for table `order`
--

LOCK TABLES `order` WRITE;
/*!40000 ALTER TABLE `order` DISABLE KEYS */;
INSERT INTO `order` (`id`, `total_fee`, `payment_type`, `user_id`, `status`, `create_time`, `pay_time`, `consign_time`, `end_time`, `close_time`, `comment_time`, `update_time`) VALUES (123865420,327900,3,2,1,'2021-07-28 11:01:41',NULL,NULL,NULL,NULL,NULL,'2021-07-28 11:01:47'),(1654779387523936258,135800,3,1,1,'2023-05-06 09:25:24',NULL,NULL,NULL,NULL,NULL,'2023-05-06 09:25:24'),(1654782927348740097,135800,3,1,1,'2023-05-06 09:39:28',NULL,NULL,NULL,NULL,NULL,'2023-05-06 09:39:28'),(1658434251768471554,120000,3,1,1,'2023-05-16 11:28:32',NULL,NULL,NULL,NULL,NULL,'2023-05-16 11:28:32'),(1658453559437434882,55400,3,1,1,'2023-05-16 12:45:15',NULL,NULL,NULL,NULL,NULL,'2023-05-16 12:45:15'),(1659160216593354754,156000,3,1,1,'2023-05-18 11:33:16',NULL,NULL,NULL,NULL,NULL,'2023-05-18 11:33:16'),(1996720635644006402,71800,3,1,1,'2025-12-04 23:17:51',NULL,NULL,NULL,NULL,NULL,'2025-12-04 23:17:51'),(2000314655263698946,106200,3,1,1,'2025-12-14 21:19:12',NULL,NULL,NULL,NULL,NULL,'2025-12-14 21:19:12'),(2000319851498840066,35400,3,1,1,'2025-12-14 21:39:51',NULL,NULL,NULL,NULL,NULL,'2025-12-14 21:39:51'),(2000323032647737346,70800,3,1,1,'2025-12-14 21:52:29',NULL,NULL,NULL,NULL,NULL,'2025-12-14 21:52:29'),(2000330633825550337,35400,3,1,2,'2025-12-14 22:22:42','2025-12-14 22:22:45',NULL,NULL,NULL,NULL,'2025-12-14 22:22:45'),(2000347185803231234,35400,3,1,2,'2025-12-14 23:28:28','2025-12-14 23:28:32',NULL,NULL,NULL,NULL,'2025-12-14 23:28:31');
/*!40000 ALTER TABLE `order` ENABLE KEYS */;
UNLOCK TABLES;

--
-- Dumping data for table `order_detail`
--

LOCK TABLES `order_detail` WRITE;
/*!40000 ALTER TABLE `order_detail` DISABLE KEYS */;
INSERT INTO `order_detail` (`id`, `order_id`, `item_id`, `num`, `name`, `spec`, `price`, `image`, `create_time`, `update_time`) VALUES (1,123865420,100000003145,2,'vivo X23 8GB+128GB 幻夜蓝 水滴屏全面屏 游戏手机 移动联通电信全网通4G手机','{\"颜色\": \"红色\", \"版本\": \"8GB+128GB\"}',95900,'https://m.360buyimg.com/mobilecms/s720x720_jfs/t1/4612/28/6223/298257/5ba22d66Ef665222f/d97ed0b25cbe8c6e.jpg!q70.jpg.webp','2021-07-28 11:05:21','2021-07-28 11:05:21'),(8,1654779387523936258,100002672274,2,'三星 Galaxy S8+（SM-G9550）6GB+128GB 谜夜黑 移动联通电信4G手机 双卡双待','{\"颜色\": \"红色\", \"版本\": \"6GB+128GB\"}',55400,'https://m.360buyimg.com/mobilecms/s720x720_jfs/t22954/298/30207467/96223/2f672221/5b233eabN82b4dedc.jpg!q70.jpg.webp','2023-05-06 09:25:24','2023-05-06 09:25:24'),(9,1654779387523936258,100002672300,1,'三星 Galaxy Note9（SM-N9600）6GB+128GB 寒霜蓝 移动联通电信4G游戏手机 双卡双待','{\"颜色\": \"蓝色\", \"版本\": \"6GB+128GB\"}',25000,'https://m.360buyimg.com/mobilecms/s720x720_jfs/t27082/302/324013085/140782/145fdd/5b8e3b98N4c3dcd05.jpg!q70.jpg.webp','2023-05-06 09:25:24','2023-05-06 09:25:24'),(10,1654782927348740097,100002672274,2,'三星 Galaxy S8+（SM-G9550）6GB+128GB 谜夜黑 移动联通电信4G手机 双卡双待','{\"颜色\": \"红色\", \"版本\": \"6GB+128GB\"}',55400,'https://m.360buyimg.com/mobilecms/s720x720_jfs/t22954/298/30207467/96223/2f672221/5b233eabN82b4dedc.jpg!q70.jpg.webp','2023-05-06 09:39:28','2023-05-06 09:39:28'),(11,1654782927348740097,100002672300,1,'三星 Galaxy Note9（SM-N9600）6GB+128GB 寒霜蓝 移动联通电信4G游戏手机 双卡双待','{\"颜色\": \"蓝色\", \"版本\": \"6GB+128GB\"}',25000,'https://m.360buyimg.com/mobilecms/s720x720_jfs/t27082/302/324013085/140782/145fdd/5b8e3b98N4c3dcd05.jpg!q70.jpg.webp','2023-05-06 09:39:28','2023-05-06 09:39:28'),(12,1658434251768471554,100002672272,1,'荣耀V20胡歌同款手机全网通 标配版 6GB+128GB 魅丽红 游戏手机 移动联通电信4G全面屏手机 双卡双待','{\"颜色\": \"红色\"}',95000,'https://m.360buyimg.com/mobilecms/s720x720_jfs/t1/8112/20/10485/366920/5c2336deEab272fe3/12b58de5020ca1a1.jpg!q70.jpg.webp','2023-05-16 11:28:32','2023-05-16 11:28:32'),(13,1658434251768471554,100002672300,1,'三星 Galaxy Note9（SM-N9600）6GB+128GB 寒霜蓝 移动联通电信4G游戏手机 双卡双待','{\"颜色\": \"蓝色\", \"版本\": \"6GB+128GB\"}',25000,'https://m.360buyimg.com/mobilecms/s720x720_jfs/t27082/302/324013085/140782/145fdd/5b8e3b98N4c3dcd05.jpg!q70.jpg.webp','2023-05-16 11:28:32','2023-05-16 11:28:32'),(14,1658453559437434882,100002672274,1,'三星 Galaxy S8+（SM-G9550）6GB+128GB 谜夜黑 移动联通电信4G手机 双卡双待','{\"颜色\": \"红色\", \"版本\": \"6GB+128GB\"}',55400,'https://m.360buyimg.com/mobilecms/s720x720_jfs/t22954/298/30207467/96223/2f672221/5b233eabN82b4dedc.jpg!q70.jpg.webp','2023-05-16 12:45:15','2023-05-16 12:45:15'),(15,1659160216593354754,100001964366,1,'OPPO A7 全面屏拍照手机 4GB+64GB 清新粉 全网通 移动联通电信4G 双卡双待手机','{\"颜色\": \"粉色\"}',65400,'https://m.360buyimg.com/mobilecms/s720x720_jfs/t25564/327/2615611632/135559/d3c69840/5bebd32eN3bf6f987.jpg!q70.jpg.webp','2023-05-18 11:33:16','2023-05-18 11:33:16'),(16,1659160216593354754,100002624512,1,'【千玺代言】华为新品 HUAWEI nova 4 极点全面屏手机 2000万超广角三摄 8GB+128GB 蜜语红 全网通双卡双待','{\"颜色\": \"红色\"}',90600,'https://m.360buyimg.com/mobilecms/s720x720_jfs/t1/20085/14/1076/149604/5c0f8dd2Ebafd3bfd/0cb34a7826cbe1c3.jpg!q70.jpg.webp','2023-05-18 11:33:16','2023-05-18 11:33:16'),(17,1996720635644006402,2120808,1,'姬龙雪 guy laroche女包 GL经典手提包女牛皮大容量单肩包女欧美时尚包包女包GS1210001-06杏色','{}',71800,'https://m.360buyimg.com/mobilecms/s720x720_jfs/t30694/267/398774087/90954/6fc143cf/5bf25358N14dadbf7.jpg!q70.jpg.webp','2025-12-04 23:17:51','2025-12-04 23:17:51'),(18,2000314655263698946,40305713537,3,'【官方正品 品牌直营】奥古狮登小白鞋女秋季透气2018新款百搭韩版休闲鞋运动鞋女鞋厚底板鞋女 浅蓝【厚底】 41','{\"颜色\": \"金色\", \"尺码\": \"41\"}',35400,'https://m.360buyimg.com/mobilecms/s720x720_jfs/t1/14147/34/2890/275451/5c225484Ebd346404/e61513be4639ee2e.jpg!q70.jpg.webp','2025-12-14 21:19:12','2025-12-14 21:19:12'),(19,2000319851498840066,40305713537,1,'【官方正品 品牌直营】奥古狮登小白鞋女秋季透气2018新款百搭韩版休闲鞋运动鞋女鞋厚底板鞋女 浅蓝【厚底】 41','{\"颜色\": \"金色\", \"尺码\": \"41\"}',35400,'https://m.360buyimg.com/mobilecms/s720x720_jfs/t1/14147/34/2890/275451/5c225484Ebd346404/e61513be4639ee2e.jpg!q70.jpg.webp','2025-12-14 21:39:51','2025-12-14 21:39:51'),(20,2000323032647737346,40305713537,2,'【官方正品 品牌直营】奥古狮登小白鞋女秋季透气2018新款百搭韩版休闲鞋运动鞋女鞋厚底板鞋女 浅蓝【厚底】 41','{\"颜色\": \"金色\", \"尺码\": \"41\"}',35400,'https://m.360buyimg.com/mobilecms/s720x720_jfs/t1/14147/34/2890/275451/5c225484Ebd346404/e61513be4639ee2e.jpg!q70.jpg.webp','2025-12-14 21:52:29','2025-12-14 21:52:29'),(21,2000330633825550337,40305713537,1,'【官方正品 品牌直营】奥古狮登小白鞋女秋季透气2018新款百搭韩版休闲鞋运动鞋女鞋厚底板鞋女 浅蓝【厚底】 41','{\"颜色\": \"金色\", \"尺码\": \"41\"}',35400,'https://m.360buyimg.com/mobilecms/s720x720_jfs/t1/14147/34/2890/275451/5c225484Ebd346404/e61513be4639ee2e.jpg!q70.jpg.webp','2025-12-14 22:22:42','2025-12-14 22:22:42'),(22,2000347185803231234,40305713537,1,'【官方正品 品牌直营】奥古狮登小白鞋女秋季透气2018新款百搭韩版休闲鞋运动鞋女鞋厚底板鞋女 浅蓝【厚底】 41','{\"颜色\": \"金色\", \"尺码\": \"41\"}',35400,'https://m.360buyimg.com/mobilecms/s720x720_jfs/t1/14147/34/2890/275451/5c225484Ebd346404/e61513be4639ee2e.jpg!q70.jpg.webp','2025-12-14 23:28:28','2025-12-14 23:28:28');
/*!40000 ALTER TABLE `order_detail` ENABLE KEYS */;
UNLOCK TABLES;

--
-- Dumping data for table `order_logistics`
--

LOCK TABLES `order_logistics` WRITE;
/*!40000 ALTER TABLE `order_logistics` DISABLE KEYS */;
INSERT INTO `order_logistics` (`order_id`, `logistics_number`, `logistics_company`, `contact`, `mobile`, `province`, `city`, `town`, `street`, `create_time`, `update_time`) VALUES (123865420,'','','李四','13838411438','上海','上海','浦东新区','航头镇','2021-07-28 11:07:01','2021-07-28 11:07:01');
/*!40000 ALTER TABLE `order_logistics` ENABLE KEYS */;
UNLOCK TABLES;

--
-- Dumping data for table `undo_log`
--

LOCK TABLES `undo_log` WRITE;
/*!40000 ALTER TABLE `undo_log` DISABLE KEYS */;
/*!40000 ALTER TABLE `undo_log` ENABLE KEYS */;
UNLOCK TABLES;
/*!40103 SET TIME_ZONE=@OLD_TIME_ZONE */;

/*!40101 SET SQL_MODE=@OLD_SQL_MODE */;
/*!40014 SET FOREIGN_KEY_CHECKS=@OLD_FOREIGN_KEY_CHECKS */;
/*!40014 SET UNIQUE_CHECKS=@OLD_UNIQUE_CHECKS */;
/*!40101 SET CHARACTER_SET_CLIENT=@OLD_CHARACTER_SET_CLIENT */;
/*!40101 SET CHARACTER_SET_RESULTS=@OLD_CHARACTER_SET_RESULTS */;
/*!40101 SET COLLATION_CONNECTION=@OLD_COLLATION_CONNECTION */;
/*!40111 SET SQL_NOTES=@OLD_SQL_NOTES */;

-- Dump completed on 2025-12-23 19:21:37
