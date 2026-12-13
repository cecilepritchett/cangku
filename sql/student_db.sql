/*
 Navicat Premium Dump SQL

 Source Server         : demo
 Source Server Type    : MySQL
 Source Server Version : 80405 (8.4.5)
 Source Host           : localhost:3306
 Source Schema         : student_db

 Target Server Type    : MySQL
 Target Server Version : 80405 (8.4.5)
 File Encoding         : 65001

 Date: 26/06/2026 13:04:02
*/

SET NAMES utf8mb4;
SET FOREIGN_KEY_CHECKS = 0;

-- ----------------------------
-- Table structure for course
-- ----------------------------
DROP TABLE IF EXISTS `course`;
CREATE TABLE `course`  (
  `id` int NOT NULL AUTO_INCREMENT COMMENT '主键ID',
  `course_no` varchar(20) CHARACTER SET utf8mb4 COLLATE utf8mb4_0900_ai_ci NOT NULL COMMENT '课程编号',
  `name` varchar(100) CHARACTER SET utf8mb4 COLLATE utf8mb4_0900_ai_ci NOT NULL COMMENT '课程名称',
  `credit` decimal(3, 1) NULL DEFAULT 0.0 COMMENT '学分',
  `teacher_name` varchar(50) CHARACTER SET utf8mb4 COLLATE utf8mb4_0900_ai_ci NULL DEFAULT NULL COMMENT '授课教师',
  `capacity` int NULL DEFAULT 60 COMMENT '容量',
  `create_time` datetime NULL DEFAULT CURRENT_TIMESTAMP COMMENT '创建时间',
  `update_time` datetime NULL DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP COMMENT '更新时间',
  PRIMARY KEY (`id`) USING BTREE,
  UNIQUE INDEX `course_no`(`course_no` ASC) USING BTREE
) ENGINE = InnoDB AUTO_INCREMENT = 21 CHARACTER SET = utf8mb4 COLLATE = utf8mb4_0900_ai_ci COMMENT = '课程信息表' ROW_FORMAT = Dynamic;

-- ----------------------------
-- Records of course
-- ----------------------------
INSERT INTO `course` VALUES (1, 'CS101', '数据结构', 3.0, '刘老师', 80, '2026-06-26 12:59:11', '2026-06-26 12:59:11');
INSERT INTO `course` VALUES (2, 'CS102', '数据库原理', 2.5, '陈老师', 70, '2026-06-26 12:59:11', '2026-06-26 12:59:11');
INSERT INTO `course` VALUES (3, 'CS103', 'Java程序设计', 3.0, '王老师', 60, '2026-06-26 12:59:11', '2026-06-26 12:59:11');
INSERT INTO `course` VALUES (4, 'CS104', '操作系统', 3.0, '张老师', 75, '2026-06-26 12:59:11', '2026-06-26 12:59:11');
INSERT INTO `course` VALUES (5, 'CS105', '计算机网络', 2.5, '李老师', 80, '2026-06-26 12:59:11', '2026-06-26 12:59:11');
INSERT INTO `course` VALUES (6, 'CS106', '算法设计与分析', 3.0, '赵老师', 65, '2026-06-26 12:59:11', '2026-06-26 12:59:11');
INSERT INTO `course` VALUES (7, 'CS107', '软件工程', 2.5, '孙老师', 70, '2026-06-26 12:59:11', '2026-06-26 12:59:11');
INSERT INTO `course` VALUES (8, 'CS108', 'Python编程', 2.0, '周老师', 85, '2026-06-26 12:59:11', '2026-06-26 12:59:11');
INSERT INTO `course` VALUES (9, 'CS109', 'Web前端开发', 2.5, '吴老师', 75, '2026-06-26 12:59:11', '2026-06-26 12:59:11');
INSERT INTO `course` VALUES (10, 'CS110', '大数据技术', 3.0, '郑老师', 60, '2026-06-26 12:59:11', '2026-06-26 12:59:11');
INSERT INTO `course` VALUES (11, 'CS111', '人工智能导论', 2.5, '钱老师', 70, '2026-06-26 12:59:11', '2026-06-26 12:59:11');
INSERT INTO `course` VALUES (12, 'CS112', '机器学习', 3.0, '冯老师', 55, '2026-06-26 12:59:11', '2026-06-26 12:59:11');
INSERT INTO `course` VALUES (13, 'CS113', '深度学习', 3.0, '陈老师', 50, '2026-06-26 12:59:11', '2026-06-26 12:59:11');
INSERT INTO `course` VALUES (14, 'CS114', '计算机组成原理', 3.0, '褚老师', 75, '2026-06-26 12:59:11', '2026-06-26 12:59:11');
INSERT INTO `course` VALUES (15, 'CS115', '编译原理', 3.0, '卫老师', 60, '2026-06-26 12:59:11', '2026-06-26 12:59:11');
INSERT INTO `course` VALUES (16, 'CS116', '离散数学', 2.5, '蒋老师', 80, '2026-06-26 12:59:11', '2026-06-26 12:59:11');
INSERT INTO `course` VALUES (17, 'CS117', '概率论与数理统计', 2.0, '沈老师', 85, '2026-06-26 12:59:11', '2026-06-26 12:59:11');
INSERT INTO `course` VALUES (18, 'CS118', 'Linux系统管理', 2.5, '韩老师', 70, '2026-06-26 12:59:11', '2026-06-26 12:59:11');
INSERT INTO `course` VALUES (19, 'CS119', '云计算技术', 3.0, '杨老师', 60, '2026-06-26 12:59:11', '2026-06-26 12:59:11');
INSERT INTO `course` VALUES (20, 'CS120', '网络安全', 3.0, '朱老师', 65, '2026-06-26 12:59:11', '2026-06-26 12:59:11');

-- ----------------------------
-- Table structure for student
-- ----------------------------
DROP TABLE IF EXISTS `student`;
CREATE TABLE `student`  (
  `id` int NOT NULL AUTO_INCREMENT COMMENT '主键ID',
  `student_no` varchar(20) CHARACTER SET utf8mb4 COLLATE utf8mb4_0900_ai_ci NOT NULL COMMENT '学号',
  `name` varchar(50) CHARACTER SET utf8mb4 COLLATE utf8mb4_0900_ai_ci NOT NULL COMMENT '姓名',
  `gender` varchar(10) CHARACTER SET utf8mb4 COLLATE utf8mb4_0900_ai_ci NULL DEFAULT '男' COMMENT '性别',
  `major` varchar(100) CHARACTER SET utf8mb4 COLLATE utf8mb4_0900_ai_ci NULL DEFAULT NULL COMMENT '专业',
  `phone` varchar(20) CHARACTER SET utf8mb4 COLLATE utf8mb4_0900_ai_ci NULL DEFAULT NULL COMMENT '手机号',
  `email` varchar(100) CHARACTER SET utf8mb4 COLLATE utf8mb4_0900_ai_ci NULL DEFAULT NULL COMMENT '邮箱',
  `create_time` datetime NULL DEFAULT CURRENT_TIMESTAMP COMMENT '创建时间',
  `update_time` datetime NULL DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP COMMENT '更新时间',
  PRIMARY KEY (`id`) USING BTREE,
  UNIQUE INDEX `student_no`(`student_no` ASC) USING BTREE
) ENGINE = InnoDB AUTO_INCREMENT = 21 CHARACTER SET = utf8mb4 COLLATE = utf8mb4_0900_ai_ci COMMENT = '学生信息表' ROW_FORMAT = Dynamic;

-- ----------------------------
-- Records of student
-- ----------------------------
INSERT INTO `student` VALUES (1, '2024001', '张三', '男', '计算机科学与技术', '13800138001', 'zhangsan@example.com', '2026-06-26 12:59:11', '2026-06-26 12:59:11');
INSERT INTO `student` VALUES (2, '2024002', '李四', '女', '软件工程', '13800138002', 'lisi@example.com', '2026-06-26 12:59:11', '2026-06-26 12:59:11');
INSERT INTO `student` VALUES (3, '2024003', '王五', '男', '网络工程', '13800138003', 'wangwu@example.com', '2026-06-26 12:59:11', '2026-06-26 12:59:11');
INSERT INTO `student` VALUES (4, '2024004', '赵六', '女', '信息安全', '13800138004', 'zhaoliu@example.com', '2026-06-26 12:59:11', '2026-06-26 12:59:11');
INSERT INTO `student` VALUES (5, '2024005', '孙七', '男', '数据科学与大数据技术', '13800138005', 'sunqi@example.com', '2026-06-26 12:59:11', '2026-06-26 12:59:11');
INSERT INTO `student` VALUES (6, '2024006', '周八', '女', '人工智能', '13800138006', 'zhouba@example.com', '2026-06-26 12:59:11', '2026-06-26 12:59:11');
INSERT INTO `student` VALUES (7, '2024007', '吴九', '男', '计算机科学与技术', '13800138007', 'wujiu@example.com', '2026-06-26 12:59:11', '2026-06-26 12:59:11');
INSERT INTO `student` VALUES (8, '2024008', '郑十', '女', '软件工程', '13800138008', 'zhengshi@example.com', '2026-06-26 12:59:11', '2026-06-26 12:59:11');
INSERT INTO `student` VALUES (9, '2024009', '钱一', '男', '网络工程', '13800138009', 'qianyi@example.com', '2026-06-26 12:59:11', '2026-06-26 12:59:11');
INSERT INTO `student` VALUES (10, '2024010', '冯二', '女', '信息安全', '13800138010', 'fenger@example.com', '2026-06-26 12:59:11', '2026-06-26 12:59:11');
INSERT INTO `student` VALUES (11, '2024011', '陈三', '男', '数据科学与大数据技术', '13800138011', 'chensan@example.com', '2026-06-26 12:59:11', '2026-06-26 12:59:11');
INSERT INTO `student` VALUES (12, '2024012', '褚四', '女', '人工智能', '13800138012', 'chusi@example.com', '2026-06-26 12:59:11', '2026-06-26 12:59:11');
INSERT INTO `student` VALUES (13, '2024013', '卫五', '男', '计算机科学与技术', '13800138013', 'weiwu@example.com', '2026-06-26 12:59:11', '2026-06-26 12:59:11');
INSERT INTO `student` VALUES (14, '2024014', '蒋六', '女', '软件工程', '13800138014', 'jiangliu@example.com', '2026-06-26 12:59:11', '2026-06-26 12:59:11');
INSERT INTO `student` VALUES (15, '2024015', '沈七', '男', '网络工程', '13800138015', 'shenqi@example.com', '2026-06-26 12:59:11', '2026-06-26 12:59:11');
INSERT INTO `student` VALUES (16, '2024016', '韩八', '女', '信息安全', '13800138016', 'hanba@example.com', '2026-06-26 12:59:11', '2026-06-26 12:59:11');
INSERT INTO `student` VALUES (17, '2024017', '杨九', '男', '数据科学与大数据技术', '13800138017', 'yangjiu@example.com', '2026-06-26 12:59:11', '2026-06-26 12:59:11');
INSERT INTO `student` VALUES (18, '2024018', '朱十', '女', '人工智能', '13800138018', 'zhushi@example.com', '2026-06-26 12:59:11', '2026-06-26 12:59:11');
INSERT INTO `student` VALUES (19, '2024019', '秦一', '男', '计算机科学与技术', '13800138019', 'qinyi@example.com', '2026-06-26 12:59:11', '2026-06-26 12:59:11');
INSERT INTO `student` VALUES (20, '2024020', '尤二', '女', '软件工程', '13800138020', 'youer@example.com', '2026-06-26 12:59:11', '2026-06-26 12:59:11');

-- ----------------------------
-- Table structure for student_course
-- ----------------------------
DROP TABLE IF EXISTS `student_course`;
CREATE TABLE `student_course`  (
  `id` int NOT NULL AUTO_INCREMENT COMMENT '主键ID',
  `student_id` int NOT NULL COMMENT '学生ID',
  `course_id` int NOT NULL COMMENT '课程ID',
  `score` decimal(5, 2) NULL DEFAULT NULL COMMENT '成绩',
  `create_time` datetime NULL DEFAULT CURRENT_TIMESTAMP COMMENT '选课时间',
  PRIMARY KEY (`id`) USING BTREE,
  UNIQUE INDEX `uk_student_course`(`student_id` ASC, `course_id` ASC) USING BTREE,
  INDEX `fk_sc_course`(`course_id` ASC) USING BTREE,
  CONSTRAINT `fk_sc_course` FOREIGN KEY (`course_id`) REFERENCES `course` (`id`) ON DELETE CASCADE ON UPDATE RESTRICT,
  CONSTRAINT `fk_sc_student` FOREIGN KEY (`student_id`) REFERENCES `student` (`id`) ON DELETE CASCADE ON UPDATE RESTRICT
) ENGINE = InnoDB AUTO_INCREMENT = 21 CHARACTER SET = utf8mb4 COLLATE = utf8mb4_0900_ai_ci COMMENT = '学生选课表' ROW_FORMAT = Dynamic;

-- ----------------------------
-- Records of student_course
-- ----------------------------
INSERT INTO `student_course` VALUES (1, 1, 1, 85.50, '2026-06-26 12:59:11');
INSERT INTO `student_course` VALUES (2, 1, 2, 78.00, '2026-06-26 12:59:11');
INSERT INTO `student_course` VALUES (3, 2, 1, 92.00, '2026-06-26 12:59:11');
INSERT INTO `student_course` VALUES (4, 2, 3, 88.50, '2026-06-26 12:59:11');
INSERT INTO `student_course` VALUES (5, 3, 2, 76.00, '2026-06-26 12:59:11');
INSERT INTO `student_course` VALUES (6, 3, 4, 90.50, '2026-06-26 12:59:11');
INSERT INTO `student_course` VALUES (7, 4, 1, 82.00, '2026-06-26 12:59:11');
INSERT INTO `student_course` VALUES (8, 4, 5, 79.50, '2026-06-26 12:59:11');
INSERT INTO `student_course` VALUES (9, 5, 3, 95.00, '2026-06-26 12:59:11');
INSERT INTO `student_course` VALUES (10, 5, 6, 87.00, '2026-06-26 12:59:11');
INSERT INTO `student_course` VALUES (11, 6, 4, 84.50, '2026-06-26 12:59:11');
INSERT INTO `student_course` VALUES (12, 6, 7, 91.00, '2026-06-26 12:59:11');
INSERT INTO `student_course` VALUES (13, 7, 5, 77.50, '2026-06-26 12:59:11');
INSERT INTO `student_course` VALUES (14, 7, 8, 89.00, '2026-06-26 12:59:11');
INSERT INTO `student_course` VALUES (15, 8, 6, 93.50, '2026-06-26 12:59:11');
INSERT INTO `student_course` VALUES (16, 8, 9, 81.00, '2026-06-26 12:59:11');
INSERT INTO `student_course` VALUES (17, 9, 7, 86.00, '2026-06-26 12:59:11');
INSERT INTO `student_course` VALUES (18, 9, 10, 79.00, '2026-06-26 12:59:11');
INSERT INTO `student_course` VALUES (19, 10, 8, 90.00, '2026-06-26 12:59:11');
INSERT INTO `student_course` VALUES (20, 10, 11, 83.50, '2026-06-26 12:59:11');

SET FOREIGN_KEY_CHECKS = 1;
