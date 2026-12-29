import 'dart:math';
import 'dart:ui';

import '../drawing.dart';

typedef _Points = List<(double, double)>;

/// Every house front of the village, back row first: left, right, roof at the left, roof at
/// the right, foot and the tone of its stone, all in pixels of the photograph (1280 by 811).
const List<(double, double, double, double, double, int)> _fronts = [
  // The scattered houses under the cliff.
  (753, 771, 196, 192, 202, 1),
  (789, 800, 189, 188, 198, 3),
  (746, 768, 211, 208, 220, 1), //
  (706, 718, 232, 229, 241, 3),
  (718, 750, 222, 219, 239, 1),
  (742, 778, 223, 221, 239, 0),
  (838, 878, 211, 211, 219, 0), (845, 880, 218, 219, 231, 3),
  // The upper right, above the mosque.
  (1300, 1400, 168, 160, 200, 0), (1212, 1302, 177, 169, 206, 0),
  (1155, 1213, 191, 183, 209, 1), (1300, 1400, 196, 190, 214, 1),
  (1180, 1243, 204, 196, 212, 0), (1140, 1181, 214, 207, 216, 3),
  (1262, 1312, 196, 193, 209, 2), (1258, 1400, 208, 204, 222, 0),
  (1140, 1248, 215, 208, 232, 1), (1258, 1330, 221, 219, 233, 2),
  (1330, 1400, 222, 218, 246, 1), (1245, 1335, 234, 230, 246, 0),
  (1100, 1228, 234, 229, 243, 0),
  // The rows left of the mosque.
  (940, 992, 203, 202, 214, 1),
  (978, 1000, 201, 200, 222, 0),
  (998, 1055, 193, 192, 213, 0),
  (980, 1000, 203, 203, 213, 3),
  (905, 956, 212, 210, 224, 0),
  (955, 985, 211, 210, 227, 1),
  (917, 950, 224, 224, 236, 2),
  (978, 1002, 225, 225, 239, 1),
  (980, 1056, 213, 212, 225, 1),
  (990, 1054, 225, 224, 241, 0),
  (882, 916, 240, 238, 254, 2),
  (915, 946, 238, 238, 262, 3),
  (940, 1002, 239, 238, 259, 0),
  (980, 1029, 241, 240, 260, 1),
  (1028, 1046, 243, 242, 259, 0),
  (880, 1002, 257, 258, 267, 1),
  (980, 1012, 258, 259, 267, 2),
  (896, 942, 262, 261, 279, 0),
  (935, 980, 266, 265, 283, 2),
  (974, 1024, 266, 267, 285, 0),
  (882, 936, 277, 278, 295, 1),
  (920, 1022, 283, 284, 295, 2),
  (913, 1021, 293, 293, 311, 0),
  (980, 1012, 305, 305, 327, 4),
  (905, 944, 309, 309, 321, 1),
  (943, 996, 310, 310, 322, 0),
  (905, 984, 320, 320, 338, 1),
  // The middle of the slope.
  (705, 742, 239, 238, 252, 0),
  (700, 735, 250, 250, 260, 2),
  (760, 795, 241, 241, 252, 1),
  (750, 791, 250, 250, 265, 0),
  (830, 866, 245, 242, 256, 4),
  (795, 821, 255, 254, 268, 1),
  (820, 890, 262, 262, 275, 2),
  (762, 801, 265, 264, 280, 0),
  (855, 886, 265, 265, 291, 1),
  (727, 743, 277, 277, 296, 3),
  (742, 767, 276, 276, 290, 2),
  (770, 803, 279, 279, 295, 0),
  (801, 823, 277, 277, 293, 2),
  (765, 811, 299, 299, 319, 1),
  (844, 906, 308, 308, 321, 0),
  (636, 661, 288, 287, 299, 1),
  (658, 690, 282, 282, 297, 0),
  (686, 706, 282, 282, 297, 1),
  (700, 720, 304, 304, 321, 1),
  (672, 706, 296, 296, 312, 2),
  (630, 663, 299, 299, 312, 3),
  (700, 729, 322, 321, 333, 0),
  (728, 766, 320, 319, 340, 1),
  (765, 813, 320, 320, 340, 0),
  (610, 637, 307, 307, 320, 4),
  (610, 641, 318, 318, 331, 1),
  (540, 601, 318, 317, 329, 1),
  (513, 522, 321, 321, 329, 3),
  (572, 586, 331, 331, 339, 3),
  (590, 608, 331, 331, 340, 0),
  (810, 880, 337, 338, 350, 0),
  (810, 878, 347, 347, 361, 1),
  (880, 975, 340, 340, 353, 0),
  (760, 813, 340, 340, 354, 1),
  (729, 766, 338, 338, 363, 2),
  (700, 731, 334, 334, 362, 1),
  (682, 729, 339, 338, 356, 0),
  (644, 701, 338, 339, 357, 2),
  (625, 643, 336, 336, 354, 3),
  (610, 641, 349, 349, 362, 3),
  (693, 731, 353, 353, 368, 0),
  (673, 694, 358, 358, 370, 1),
  (630, 673, 355, 355, 370, 0),
  (548, 577, 349, 349, 363, 4),
  (499, 546, 356, 356, 366, 1),
  (565, 603, 361, 362, 380, 3),
  (509, 566, 365, 365, 378, 2),
  (706, 760, 366, 366, 388, 1),
  (595, 633, 371, 372, 386, 0),
  (632, 669, 368, 369, 386, 1),
  (668, 707, 373, 375, 388, 2),
  (505, 541, 376, 376, 396, 0),
  (530, 563, 375, 375, 394, 2),
  (560, 601, 382, 384, 400, 1),
  (692, 766, 386, 388, 402, 0),
  (620, 643, 387, 387, 402, 1),
  (640, 682, 388, 388, 406, 2),
  (682, 703, 396, 396, 416, 1), (700, 748, 398, 400, 420, 3),
  // The lower rows.
  (801, 839, 359, 359, 382, 4),
  (838, 878, 357, 359, 379, 0),
  (878, 919, 352, 353, 369, 4),
  (918, 976, 352, 352, 364, 1),
  (895, 961, 373, 375, 387, 0),
  (892, 948, 385, 386, 417, 1),
  (790, 836, 381, 382, 393, 1),
  (783, 833, 391, 393, 421, 0),
  (834, 884, 387, 388, 411, 1),
  (882, 893, 394, 394, 409, 3),
  (828, 881, 408, 411, 422, 3),
  (846, 882, 423, 423, 435, 1),
  (812, 882, 434, 437, 453, 0),
  (893, 946, 424, 427, 448, 4),
  (857, 914, 455, 457, 489, 0),
  (535, 591, 404, 404, 420, 0),
  (555, 592, 410, 410, 420, 4),
  (600, 661, 407, 411, 431, 1),
  (459, 483, 416, 416, 431, 5),
  (482, 494, 416, 416, 432, 1),
  (571, 606, 425, 429, 442, 2),
  (604, 644, 430, 433, 443, 0), (679, 759, 416, 420, 441, 0),
  // Under the mosque and out to the right.
  (1180, 1223, 277, 277, 299, 1),
  (1096, 1181, 282, 278, 296, 0),
  (1085, 1123, 295, 293, 305, 3),
  (1122, 1181, 287, 286, 302, 4),
  (1222, 1400, 283, 279, 299, 0),
  (1222, 1400, 297, 293, 307, 1),
  (1090, 1136, 303, 302, 316, 1),
  (1165, 1196, 297, 297, 320, 4),
  (1190, 1238, 306, 306, 325, 1),
  (1236, 1400, 305, 302, 324, 0),
  (1095, 1121, 314, 314, 328, 3),
  (1060, 1112, 326, 326, 345, 0),
  (1106, 1131, 327, 327, 342, 1),
  (1020, 1052, 346, 347, 366, 1),
  (1170, 1279, 336, 338, 351, 0),
  (1158, 1237, 348, 349, 374, 1),
  (1096, 1161, 353, 352, 380, 3),
  (1285, 1400, 353, 349, 380, 0),
  (1048, 1083, 359, 359, 387, 3),
  (1032, 1127, 390, 392, 417, 2),
  (1158, 1227, 418, 421, 451, 1),
  // Left, down towards the orchards.
  (395, 421, 406, 406, 421, 4),
  (375, 394, 411, 411, 431, 3),
  (420, 441, 412, 412, 434, 4),
  (440, 461, 417, 417, 434, 1),
  (446, 486, 432, 434, 452, 2),
  (408, 447, 435, 436, 456, 6),
  (420, 462, 449, 451, 462, 2),
  (350, 373, 442, 442, 456, 7),
  (410, 456, 466, 470, 488, 4),
  (365, 391, 466, 468, 482, 1),
  (322, 346, 465, 465, 474, 4),
  (324, 346, 473, 473, 498, 1),
  (307, 350, 502, 504, 514, 2), (515, 548, 497, 498, 514, 3),
];

/// The windows and doors by the colour of their paint: blue, green, unlit and white.
const List<_Points> _windows = [
  [
    (1220, 180),
    (1235, 179),
    (1251, 178),
    (1267, 176),
    (1320, 172),
    (1340, 170),
    (1196, 203), //
    (1276, 197),
    (1320, 198),
    (1220, 212),
    (1113, 236),
    (1126, 236),
    (1137, 234),
    (1149, 233),
    (1179, 234),
    (1006, 198),
    (1018, 198),
    (992, 215),
    (1007, 216),
    (1023, 215),
    (986, 243),
    (985, 252), (1015, 244), (1043, 245), (960, 205), (971, 204), (986, 204), (992, 214),
    (945, 242), (953, 241), (998, 241), (958, 250), (969, 250), (985, 250), (942, 268),
    (968, 268), (888, 280), (894, 280), (913, 280), (929, 286), (946, 286), (963, 287),
    (981, 287), (998, 287), (1013, 287), (984, 313), (985, 315), (727, 224), (733, 223),
    (727, 231), (771, 243), (779, 243), (774, 256), (836, 246), (847, 246), (768, 267),
    (774, 267), (809, 279), (817, 279), (809, 286), (847, 212), (872, 213), (860, 220),
    (866, 220), (665, 284), (672, 284), (665, 291), (730, 323), (735, 323), (776, 331),
    (784, 331), (815, 339), (825, 339), (736, 352), (745, 352), (754, 351), (669, 342),
    (675, 342), (669, 350), (675, 350), (632, 359), (638, 359), (643, 359), (675, 361),
    (598, 374), (603, 374), (608, 374), (635, 373), (642, 373), (672, 378), (679, 377),
    (687, 378), (509, 379), (517, 379), (524, 379), (520, 388), (595, 333), (603, 333),
    (613, 413), (621, 414), (628, 414), (613, 421), (622, 422), (628, 422), (840, 390),
    (869, 391), (841, 401), (855, 401), (828, 384), (906, 439), (1112, 296), (1095, 306),
    (1108, 306),
    (1168, 299),
    (1188, 300),
    (1238, 287),
    (1268, 299),
    (1300, 286),
    (1340, 285),
    (1094, 317),
    (1184, 340),
    (1196, 340),
    (1211, 340),
    (1048, 394),
    (1060, 395),
    (1095, 394),
    (1108, 394), (692, 419), (701, 420), (1310, 308), (561, 367), (548, 367),
  ],
  [
    (1168, 192),
    (1177, 191),
    (1190, 190),
    (1204, 188),
    (1212, 201),
    (1146, 219),
    (1160, 218), //
    (1175, 216),
    (1002, 227),
    (1018, 227),
    (1033, 227),
    (1048, 227),
    (1051, 216),
    (1040, 215),
    (984, 269),
    (1000, 269),
    (1015, 269),
    (984, 277),
    (1000, 277),
    (1015, 277),
    (963, 214),
    (945, 226), (925, 242), (914, 250), (896, 259), (952, 260), (905, 264), (926, 264),
    (905, 272), (925, 272), (904, 280), (953, 312), (968, 312), (913, 322), (925, 322),
    (938, 322), (967, 322), (910, 331), (924, 330), (941, 331), (714, 241), (723, 241),
    (732, 240), (763, 251), (778, 282), (787, 282), (796, 282), (787, 289), (796, 289),
    (708, 324), (716, 324), (769, 322), (784, 322), (769, 331), (861, 340), (870, 340),
    (898, 342), (911, 342), (938, 342), (956, 342), (966, 342), (766, 342), (772, 342),
    (781, 342), (712, 346), (724, 346), (648, 350), (611, 321), (622, 321), (652, 373),
    (658, 373), (663, 377), (734, 370), (747, 370), (724, 380), (733, 380), (564, 386),
    (574, 386), (664, 391), (578, 432), (592, 432), (865, 361), (904, 376), (937, 377),
    (902, 387), (836, 412), (853, 413), (866, 413), (855, 425), (866, 469), (902, 470),
    (1127, 304),
    (1146, 289),
    (1159, 289),
    (1228, 299),
    (1247, 298),
    (1269, 308),
    (1070, 330),
    (1083, 329),
    (1096, 329),
    (1244, 341),
    (1179, 352),
    (1214, 352),
    (1166, 438),
    (1202, 439),
    (1330, 308), (1370, 306), (423, 453), (432, 453), (439, 453), (713, 344), (876, 281),
  ],
  [
    (758, 196),
    (763, 195),
    (768, 195),
    (746, 231),
    (754, 230),
    (1273, 211),
    (986, 206), //
    (995, 206), (984, 285), (850, 311), (861, 311), (871, 311), (882, 311), (785, 303),
    (803, 304), (645, 303), (555, 321), (563, 322), (576, 333), (840, 339), (850, 339),
    (816, 350), (828, 350), (845, 362), (858, 362), (791, 394), (804, 395), (819, 395),
    (790, 403), (804, 404), (818, 405), (790, 412), (804, 413), (819, 413), (803, 383),
    (816, 383), (710, 390), (722, 390), (734, 390), (750, 390), (711, 368), (718, 368),
    (724, 368), (570, 365), (580, 365), (590, 365), (872, 438), (820, 438), (834, 440),
    (850, 441), (608, 435), (618, 436), (636, 436), (683, 430), (689, 431), (696, 431),
    (1106, 286),
    (1112, 286),
    (1183, 283),
    (1190, 283),
    (1203, 282),
    (1122, 329),
    (1102, 317),
    (1117, 317),
    (1055, 364),
    (1057, 372),
    (1184, 365),
    (1198, 366),
    (450, 443),
    (456, 443),
    (438, 440), (437, 472), (449, 474), (450, 481), (540, 407), (547, 407), (513, 323),
    (884, 364), (895, 364), (906, 364), (520, 502), (536, 502), (884, 397),
  ],
  [
    (1257, 235),
    (1276, 234),
    (922, 226),
    (936, 226),
    (677, 298),
    (685, 298),
    (736, 341), //
    (745, 341), (649, 341), (656, 341), (803, 257), (811, 257), (723, 251), (975, 330),
    (884, 354), (895, 355), (906, 355), (920, 388), (936, 388), (901, 396), (919, 398),
    (935, 399), (634, 414), (906, 428), (867, 459), (902, 460), (449, 435), (456, 436),
    (463, 436), (959, 330),
  ],
];

/// The broad windows, porches and doors: left, top, width, height and paint.
const List<(double, double, double, double, int)> _bays = [
  (963, 241, 8, 7, 0), (982, 241, 8, 7, 0), (995, 249, 8, 8, 0), (996, 241, 9, 7, 0), //
  (996, 251, 9, 7, 0), (952, 267, 8, 7, 0), (912, 263, 8, 7, 1), (988, 260, 8, 5, 1),
  (1264, 224, 18, 6, 1),
  (1253, 285, 12, 8, 0),
  (1179, 298, 8, 8, 0),
  (1128, 289, 7, 8, 1),
  (923, 342, 8, 5, 1), (913, 376, 9, 7, 1), (850, 390, 9, 8, 0), (759, 258, 8, 7, 1),
  (1193, 351, 9, 9, 1), (1182, 437, 6, 11, 1), (881, 470, 7, 17, 2), (568, 389, 6, 6, 4),
  (920, 296, 5, 9, 2), (932, 296, 5, 8, 2), (945, 296, 5, 11, 2), (959, 296, 5, 9, 2),
  (973, 296, 5, 9, 2), (987, 296, 5, 9, 2), (1003, 296, 5, 9, 2),
  (1163, 422, 7, 10, 2), (1181, 423, 7, 10, 2), (1199, 424, 7, 10, 2),
  (1041, 278, 44, 11, 2),
  (1085, 278, 13, 11, 5),
  (1040, 291, 45, 21, 2),
  (1043, 300, 14, 3, 4),
  (642, 391, 17, 9, 2),
  (381, 416, 12, 11, 4),
  (375, 412, 6, 18, 2),
  (408, 440, 11, 14, 2),
  (1064, 404, 58, 11, 2), (440, 548, 13, 8, 2),
];

/// Porches with posts and a painted rail: left, right, top, foot and paint.
const List<(double, double, double, double, int)> _porches = [
  (1027, 1052, 194, 211, 0), (1187, 1209, 210, 227, 0), (1158, 1178, 206, 211, 0), //
  (917, 953, 213, 222, 1), (884, 908, 241, 250, 0), (909, 940, 310, 319, 1),
  (742, 766, 278, 288, 0), (626, 641, 338, 346, 0), (694, 713, 355, 364, 1),
  (679, 691, 359, 368, 0), (684, 699, 398, 406, 0), (1096, 1124, 354, 367, 1),
  (917, 940, 428, 438, 3), (877, 890, 458, 468, 1), (1191, 1223, 310, 322, 0),
  (857, 884, 267, 278, 1), (611, 635, 309, 316, 3), (728, 741, 279, 290, 1),
  (540, 557, 379, 391, 3), (611, 638, 351, 359, 3),
];

/// The trees between the houses and on the slope below: middle, height of the middle, size.
const List<(double, double, double)> _trees = [
  (798, 166, 15), (813, 199, 17), (886, 205, 14), (744, 208, 9), (875, 138, 13), //
  (953, 149, 11), (788, 164, 8), (780, 196, 9), (1070, 191, 15), (1095, 201, 20),
  (1122, 206, 24), (1142, 196, 13), (1067, 226, 15), (1055, 250, 17), (1070, 264, 14),
  (1250, 214, 12), (1262, 256, 14), (1276, 258, 14), (1360, 236, 15), (741, 254, 9),
  (850, 226, 9),
  (902, 236, 9),
  (742, 306, 10),
  (840, 281, 17),
  (858, 278, 10),
  (820, 311, 12),
  (745, 270, 8), (805, 332, 11), (1010, 316, 17), (1143, 321, 20), (1074, 303, 10),
  (1215, 303, 11), (1060, 331, 10), (650, 322, 12), (620, 344, 12), (505, 372, 12),
  (496, 392, 13), (590, 394, 11), (612, 392, 13), (602, 408, 10), (780, 370, 23),
  (886, 414, 9), (1000, 371, 18), (1022, 370, 17), (1040, 368, 12), (968, 388, 20),
  (1008, 392, 20), (985, 402, 16), (960, 424, 20), (985, 418, 14), (1130, 370, 19),
  (1165, 392, 10), (1080, 456, 18), (1066, 402, 9), (948, 456, 18), (925, 468, 20),
  (885, 508, 21), (866, 500, 14), (838, 456, 14), (838, 466, 13), (820, 492, 21),
  (790, 446, 21), (790, 482, 18), (742, 480, 19), (765, 472, 17), (755, 440, 13),
  (713, 450, 21), (690, 492, 17), (660, 446, 24), (668, 478, 20), (628, 472, 20),
  (645, 432, 14), (606, 510, 13), (562, 452, 21), (536, 436, 16), (512, 452, 20),
  (488, 456, 16), (472, 480, 18), (492, 488, 15), (478, 440, 11), (502, 498, 10),
  (353, 481, 18), (314, 524, 15), (334, 530, 10), (372, 526, 24), (400, 520, 24),
  (428, 524, 24), (456, 520, 18), (382, 552, 22), (408, 548, 22), (344, 582, 20),
  (322, 594, 20),
  (400, 600, 18),
  (466, 572, 14),
  (420, 432, 8),
  (700, 526, 18),
  (735, 552, 14),
  (762, 548, 17), (785, 552, 14), (720, 546, 10), (568, 546, 19), (552, 562, 14),
  (606, 578, 17), (632, 566, 20), (626, 584, 14), (682, 564, 8), (895, 556, 19),
  (872, 548, 13), (886, 582, 19), (862, 600, 17), (882, 628, 12), (703, 626, 17),
  (950, 538, 14), (1023, 540, 26), (1030, 556, 18), (1175, 492, 28), (1160, 500, 16),
  (1206, 540, 21), (1230, 568, 18), (1115, 540, 10), (1000, 486, 18), (1022, 478, 14),
  (940, 672, 19), (800, 636, 14), (800, 700, 20), (1345, 520, 24), (1320, 470, 14),
  (640, 690, 30), (610, 700, 28), (700, 684, 22), (735, 688, 24), (760, 694, 16),
];

/// A tree of the slope: a dark crown, its lit clumps and the shadow it throws.
void _crown(Canvas canvas, Random random, double x, double y, double r) {
  final dark = Path(), middle = Path(), light = Path();
  // No two crowns lean the same way, and their edge is ragged with single boughs.
  final tall = .78 + random.nextDouble() * .4, lean = (random.nextDouble() - .5) * r * .5;
  for (var i = 0; i < 7; i++) {
    final a = i * 2 * pi / 7 + random.nextDouble() * .8;
    final d = r * (.3 + random.nextDouble() * .32);
    final size = r * (.5 + random.nextDouble() * .5);
    dark.addOval(
      Rect.fromCenter(
        center: Offset(x + cos(a) * d - sin(a) * lean * .4, y + sin(a) * d * tall),
        width: size * 1.5,
        height: size * 1.2,
      ),
    );
  }
  for (var i = 0; i < 8 + r * .6; i++) {
    final a = random.nextDouble() * 2 * pi, d = r * (.72 + random.nextDouble() * .3);
    final size = r * (.12 + random.nextDouble() * .14) + .8;
    dark.addOval(
      Rect.fromCenter(
        center: Offset(x + cos(a) * d - sin(a) * lean * .5, y + sin(a) * d * tall),
        width: size * 2,
        height: size * 1.5,
      ),
    );
  }
  for (var i = 0; i < 9 + r * 1.1; i++) {
    final a = random.nextDouble() * 2 * pi, d = sqrt(random.nextDouble()) * r * .86;
    final size = r * (.06 + random.nextDouble() * .1) + .9;
    final lit = i % 5 < 2;
    (lit ? light : middle).addOval(
      Rect.fromCenter(
        center: Offset(
          x + cos(a) * d - sin(a) * lean * .5 + (lit ? r * .1 : 0),
          y + sin(a) * d * tall * .9 - (lit ? r * .2 : 0),
        ),
        width: size * 2.6,
        height: size * 1.6,
      ),
    );
  }
  canvas
    ..drawOval(
      Rect.fromCenter(
        center: Offset(x - r * .3, y + r * .86),
        width: r * 2,
        height: r * .5,
      ),
      Paint()..color = const Color(0x55402A2E),
    )
    ..drawPath(dark, fillOf(0x23483A))
    ..drawPath(middle, fillOf(0x3A6445))
    ..drawPath(light, fillOf(0x708E4A));
}

/// The great mosque of the village: three turrets, two rows of arches and the open loggia.
void _mosque(Canvas canvas) {
  canvas
    ..drawPath(
      polygon(const [(1072, 246), (1184, 238), (1184, 279), (1140, 281), (1068, 277)]),
      fillOf(0xDDC096),
    )
    ..drawPath(
      polygon(const [(1074, 246), (1142, 241), (1142, 246), (1073, 252)]),
      fillOf(0x8E6A4E),
    )
    ..drawPath(
      polygon(const [(1070, 251), (1143, 245), (1143, 247.4), (1070, 253.6)]),
      fillOf(0xF3E2BC),
    )
    ..drawPath(
      polygon(const [(1148, 246), (1184, 243), (1184, 245.4), (1148, 248.4)]),
      fillOf(0xF3E2BC),
    );
  final arches = Path(), rims = Path();
  void arch(double x, double y, double w, double h) {
    rims.addPath(archway(x, y + 1, w + 2, h + 1.6, pointed: false), Offset.zero);
    arches.addPath(archway(x, y, w, h, pointed: false), Offset.zero);
  }

  for (final x in const [
    1077.0,
    1084.0,
    1090.5,
    1097.5,
    1116.0,
    1123.0,
    1130.0,
    1137.0,
  ]) {
    arch(x, 262.6 - (x - 1077) * .04, 4, 7);
    arch(x - .8, 273 - (x - 1077) * .03, 4, 7.4);
  }
  arch(1106, 261, 3, 7);
  arch(1105.4, 271.6, 3, 6.4);
  for (final x in const [1151.5, 1158.5]) {
    arch(x, 258.6, 4, 7);
    arch(x, 274, 4, 11.6);
  }
  for (final x in const [1171.5, 1178.5]) {
    arch(x, 257.6, 4, 7);
    arch(x, 268.6, 4, 7.4);
  }
  // The block at the right end, rounded at its corner.
  canvas.drawPath(
    Path()
      ..moveTo(1184, 241)
      ..lineTo(1240, 238)
      ..lineTo(1240, 256)
      ..quadraticBezierTo(1236, 270, 1232, 277)
      ..lineTo(1184, 279)
      ..close(),
    fillOf(0xD2B083),
  );
  for (final (l, w) in const [
    (1189.0, 7.0),
    (1199.0, 11.0),
    (1213.0, 8.0),
    (1224.0, 7.0),
  ]) {
    canvas.drawRect(Rect.fromLTWH(l, 242.4, w, 9), fillOf(0x4E3A38));
  }
  canvas
    ..drawPath(
      polygon(const [(1182, 239.6), (1247, 236.6), (1247, 239), (1182, 242)]),
      fillOf(0xF3E2BC),
    )
    ..drawPath(
      Path()
        ..moveTo(1182, 252)
        ..lineTo(1222, 250.6)
        ..quadraticBezierTo(1236, 250.6, 1243, 251.6)
        ..quadraticBezierTo(1236, 254.4, 1222, 254)
        ..lineTo(1182, 255)
        ..close(),
      fillOf(0xF3E2BC),
    );
  for (final x in const [1193.0, 1207.0, 1218.0]) {
    canvas.drawRect(
      Rect.fromCenter(center: Offset(x, 260), width: 4, height: 4),
      fillOf(0x4E3A38),
    );
    arch(x - .6, 275, 4, 8);
  }
  canvas
    ..drawPath(rims, fillOf(0xF3E2BC))
    ..drawPath(arches, fillOf(0x4E3A38));
  for (final (x, top, foot) in const [
    (1070.5, 239.0, 277.0), (1145.5, 229.5, 280.0), (1165.5, 228.5, 279.0), //
  ]) {
    canvas
      ..drawRect(Rect.fromLTRB(x - 2.4, top + 10, x + 2.4, foot), fillOf(0xEFD9AE))
      ..drawRect(Rect.fromLTRB(x - 2.4, top + 10, x - .6, foot), fillOf(0xB48D66))
      ..drawRect(Rect.fromLTRB(x - 3.4, top + 8, x + 3.4, top + 10.4), fillOf(0xF3E2BC))
      ..drawRect(Rect.fromLTRB(x - 1.8, top + 4, x + 1.8, top + 8), fillOf(0xD9BC8E))
      ..drawPath(
        polygon([(x - 2.4, top + 4.4), (x, top - 1.6), (x + 2.4, top + 4.4)]),
        fillOf(0xEFD9AE),
      );
  }
}

/// Hewraman Takht in the last sun: the roofs of one row are the street of the next, up the
/// whole mountainside, with blue and green windows and orchards below.
void hewraman(Canvas canvas) {
  final random = Random(41);
  drawSky(canvas, 0x173A66, 0x235481, 0x3F7C9D);
  drawCloud(canvas, -430, -372, 190, const Color(0x40DCEBF0));
  drawCloud(canvas, 330, -1040, 230, const Color(0x24DCEBF0));
  drawBirds(canvas, const Color(0xFFDCE8E6), const [
    (-300, -392, 30), (-262, -412, 22), (-338, -416, 20), //
  ]);
  // From here the numbers are those of the photograph, 1280 by 811.
  canvas
    ..save()
    ..scale(1.1)
    ..translate(-850, -405);
  void patch(int color, _Points shape) => canvas.drawPath(polygon(shape), fillOf(color));
  void strokes(
    int color,
    double width,
    int count,
    Rect area,
    double lean,
    double length, [
    Path? inside,
  ]) {
    final lines = <Offset>[];
    for (var i = 0; i < count; i++) {
      final at = Offset(
        area.left + random.nextDouble() * area.width,
        area.top + random.nextDouble() * area.height,
      );
      if (inside != null && !inside.contains(at)) continue;
      final l = length * (.4 + random.nextDouble());
      lines.addAll([at, at + Offset(l, l * lean)]);
    }
    canvas.drawPoints(PointMode.lines, lines, lineOf(color, width));
  }

  // The far peak at the head of the valley and the bare mountain across it.
  patch(0x9C7C92, const [
    (300, 240), (330, 224), (370, 218), (395, 205), (440, 210), (490, 195), (530, 182), //
    (560, 198), (600, 212), (640, 420), (300, 420),
  ]);
  patch(0x84677F, const [
    (300, 240), (330, 224), (370, 218), (395, 205), (412, 222), (440, 210), (470, 226), //
    (492, 218),
    (530, 182),
    (520, 214),
    (548, 232),
    (500, 256),
    (440, 280),
    (380, 270),
    (300, 262),
  ]);
  final across = polygon(const [
    (-20, 92), (60, 115), (100, 124), (170, 145), (230, 180), (285, 210), (320, 232), //
    (352, 262), (384, 290), (372, 318), (330, 340), (250, 372), (120, 420), (-20, 470),
  ]);
  canvas.drawPath(across, fillOf(0x7A6079));
  patch(0x927389, const [
    (60, 115), (100, 124), (170, 145), (230, 180), (285, 210), (320, 232), (352, 262), //
    (290, 252), (230, 226), (150, 190),
  ]);
  strokes(0x644C68, 2, 150, const Rect.fromLTRB(-10, 130, 370, 430), .5, 16, across);
  strokes(0xA98A9A, 1.6, 90, const Rect.fromLTRB(-10, 130, 370, 430), .5, 12, across);
  // The walnut orchards that fill the valley floor.
  final valley = polygon(const [
    (350, 262), (420, 262), (452, 286), (470, 330), (440, 420), (330, 560), (-20, 660), //
    (-20, 450), (100, 420), (250, 376), (372, 318), (384, 290),
  ]);
  canvas.drawPath(valley, fillOf(0x1E4E48));
  final leaves = Path(), shine = Path();
  for (var i = 0; i < 300; i++) {
    final at = Offset(-20 + random.nextDouble() * 490, 262 + random.nextDouble() * 390);
    if (!valley.contains(at)) continue;
    final r = 1.6 + (at.dy - 262) * .012;
    leaves.addOval(Rect.fromCenter(center: at, width: r * 2.8, height: r * 2));
    if (i % 3 == 0) {
      shine.addOval(
        Rect.fromCenter(center: at - Offset(0, r * .5), width: r * 1.6, height: r),
      );
    }
  }
  canvas
    ..drawPath(leaves, fillOf(0x2E6852))
    ..drawPath(shine, fillOf(0x4E8558));

  // The mountainside of the village, in dry gold.
  final slope = polygon(const [
    (300, 640), (306, 470), (330, 402), (395, 345), (430, 300), (500, 268), (560, 248), //
    (584, 226),
    (640, 150),
    (690, 112),
    (715, 85),
    (740, 80),
    (765, 92),
    (830, 72),
    (870, 62),
    (900, 45), (940, 28), (985, 20), (1012, 0), (1070, -10), (1150, -16), (1230, -20),
    (1310, -32), (1560, -44), (1560, 1100), (300, 1100),
  ]);
  canvas.drawPath(slope, fillOf(0xD29C4C));
  patch(0xE8B45C, const [
    (395, 345), (430, 300), (500, 268), (560, 248), (600, 222), (690, 206), (720, 214), //
    (640, 262), (560, 300), (500, 330), (430, 352),
  ]);
  patch(0xE8B45C, const [
    (765, 92), (830, 72), (846, 96), (826, 130), (800, 150), (790, 128), //
  ]);
  patch(0xC4873C, const [
    (930, 60),
    (1100, 40),
    (1300, 10),
    (1560, 0),
    (1560, 200),
    (1180, 190),
    (1010, 192), //
    (900, 210), (820, 230), (800, 172), (850, 120),
  ]);
  strokes(0xB57A34, 1.8, 380, const Rect.fromLTRB(420, 312, 1420, 660), .28, 11);
  strokes(0xF0C674, 1.6, 280, const Rect.fromLTRB(420, 312, 1420, 660), .22, 10);
  // Dry grass, bare earth and stones on the open slope.
  final straw = Path(), earth = Path();
  for (var i = 0; i < 90; i++) {
    final x = 480 + random.nextDouble() * 900, y = 470 + random.nextDouble() * 190;
    final w = 22 + random.nextDouble() * 60, h = 4 + random.nextDouble() * 9;
    (i.isEven ? straw : earth).addPolygon([
      Offset(x, y),
      Offset(x + w * .3, y - h * .4),
      Offset(x + w * .8, y),
      Offset(x + w, y + h * .5), //
      Offset(x + w * .6, y + h), Offset(x + w * .2, y + h * .7),
    ], true);
  }
  canvas
    ..drawPath(straw, fillOf(0xEBBB62))
    ..drawPath(earth, fillOf(0xC4853A));

  // The crags: the grey knob on the left, the second cliff, and the ledges to the right.
  void crag(_Points outline, int color, int count, double lean) {
    final shape = polygon(outline);
    final r = shape.getBounds();
    canvas
      ..drawPath(shape, fillOf(color))
      ..save()
      ..clipPath(shape);
    final dark = Path(), light = Path(), deep = <Offset>[];
    for (var i = 0; i < count; i++) {
      final x = r.left + random.nextDouble() * r.width,
          y = r.top + random.nextDouble() * r.height;
      final w = 5 + random.nextDouble() * 13, h = 3 + random.nextDouble() * 9;
      (i.isEven ? dark : light).addPolygon([
        Offset(x, y),
        Offset(x + w * .6, y - h * .5 + w * lean),
        Offset(x + w, y + h * .2 + w * lean),
        Offset(x + w * .7, y + h),
        Offset(x + w * .1, y + h * .7),
      ], true);
      deep.addAll([Offset(x, y + h), Offset(x + w * .9, y + h + w * lean)]);
    }
    canvas
      ..drawPath(dark, fillOf(0x9A6F5C))
      ..drawPath(light, fillOf(0xD9AC82))
      ..drawPoints(PointMode.lines, deep, lineOf(0x6E4A48, 1.5))
      ..restore();
  }

  crag(
    const [
      (584, 226),
      (604, 206),
      (622, 184),
      (640, 150),
      (664, 128),
      (690, 112),
      (700, 98), //
      (715, 85),
      (740, 80),
      (756, 90),
      (766, 108),
      (786, 128),
      (790, 150),
      (776, 178),
      (760, 196),
      (720, 208), (690, 204), (640, 208), (606, 220),
    ],
    0xB88A6E,
    190,
    .5,
  );
  crag(
    const [
      (835, 72),
      (870, 62),
      (900, 45),
      (940, 28),
      (985, 20),
      (990, 40),
      (960, 62),
      (930, 80), //
      (900, 92), (872, 118), (842, 124), (828, 128), (846, 98),
    ],
    0xB88A6E,
    80,
    .1,
  );
  // The ledges above the houses: long broken beds, one over the other, up to the crest.
  final ledges = polygon(const [
    (985, 22),
    (1000, 8),
    (1014, -2),
    (1070, -11),
    (1150, -17),
    (1230, -21),
    (1310, -33), //
    (1420, -38),
    (1420, 152),
    (1290, 162),
    (1212, 174),
    (1150, 186),
    (1060, 186),
    (1000, 192),
    (930, 202), (850, 212), (822, 196), (806, 172), (812, 150), (846, 128), (880, 118), //
    (902, 94), (934, 80), (964, 62),
  ]);
  canvas
    ..drawPath(ledges, fillOf(0xC48F5C))
    ..save()
    ..clipPath(ledges);
  final shadowed = Path(), sunlit = Path(), grass = Path(), cracks = <Offset>[];
  for (var row = 0; row < 17; row++) {
    for (var x = 790.0 + random.nextDouble() * 40; x < 1420;) {
      final w = 18 + random.nextDouble() * 62, h = 4 + random.nextDouble() * 9;
      final y = -20 + row * 14 - (x - 1100) * .1 + random.nextDouble() * 12;
      final y1 = y - w * (.02 + random.nextDouble() * .2);
      final bed = [
        Offset(x, y + h * .4),
        Offset(x + w * .16, y - h * .3),
        Offset(x + w * .42, y1 + h * .35),
        Offset(x + w * .7, y1 - h * .3),
        Offset(x + w, y1 + h * .3),
        Offset(x + w * .9, y1 + h),
        Offset(x + w * .5, y1 + h * 1.35),
        Offset(x + w * .1, y + h),
      ];
      switch (random.nextInt(9)) {
        case < 3:
          sunlit.addPolygon(bed, true);
        case < 5:
          grass.addPolygon(bed, true);
        case < 8:
          shadowed.addPolygon(bed, true);
      }
      for (var k = 0; k < 3; k++) {
        final at = Offset(x + w * random.nextDouble(), y + h * .2);
        cracks.addAll([
          at,
          at + Offset(-2 + random.nextDouble() * 3, 3 + random.nextDouble() * 6),
        ]);
      }
      if (random.nextBool()) cracks.addAll([bed[7], bed[6], bed[6], bed[5]]);
      x += w + random.nextDouble() * 22;
    }
  }
  canvas
    ..drawPath(grass, fillOf(0xE3AE58))
    ..drawPath(shadowed, fillOf(0x9A6A50))
    ..drawPath(sunlit, fillOf(0xDDB184))
    ..drawPoints(PointMode.lines, cracks, lineOf(0x6E4A48, 1.3))
    ..restore();
  crag(
    const [
      (795, 176),
      (806, 190),
      (828, 210),
      (840, 232),
      (826, 246),
      (806, 246),
      (796, 230), //
      (790, 204),
    ],
    0x8A6250,
    20,
    .4,
  );
  // Shrubs on the bare rock.
  final shrubs = Path();
  for (var i = 0; i < 90; i++) {
    final at = Offset(690 + random.nextDouble() * 710, -10 + random.nextDouble() * 200);
    if (!slope.contains(at + const Offset(0, -6))) continue;
    final r = 1.6 + random.nextDouble() * 3.4;
    shrubs.addOval(Rect.fromCenter(center: at, width: r * 2.4, height: r * 1.8));
  }
  canvas.drawPath(shrubs, fillOf(0x3F6442));
  for (final (x, y, r) in const [
    (430.0, 330.0, 5.0), (549.0, 302.0, 6.0), (567.0, 299.0, 5.0), (594.0, 295.0, 5.0), //
    (535.0, 316.0, 5.0), (532.0, 324.0, 6.0), (543.0, 328.0, 5.0), (524.0, 350.0, 8.0),
    (505.0, 330.0, 5.0), (485.0, 338.0, 8.0), (462.0, 372.0, 12.0), (440.0, 385.0, 9.0),
    (464.0, 392.0, 10.0), (606.0, 304.0, 7.0), (632.0, 270.0, 8.0), (648.0, 264.0, 8.0),
    (672.0, 244.0, 6.0), (300.0, 500.0, 12.0), (320.0, 440.0, 10.0), (345.0, 412.0, 9.0),
  ]) {
    _crown(canvas, random, x, y, r);
  }

  // The earth and dry walls the houses are packed into.
  final village = polygon(const [
    (560, 330),
    (640, 296),
    (700, 246),
    (760, 218),
    (850, 208),
    (1000, 192),
    (1150, 186), //
    (1300, 160),
    (1420, 150),
    (1420, 390),
    (1290, 384),
    (1240, 380),
    (1120, 392),
    (1030, 420),
    (960, 440), (880, 450), (760, 442), (640, 440), (480, 440), (470, 400), (500, 350),
  ]);
  canvas.drawPath(village, fillOf(0xB98650));
  const packed = Rect.fromLTRB(480, 220, 1420, 446);
  strokes(0x8F6442, 2.2, 340, packed, -.04, 9, village);
  strokes(0xDDB47C, 1.8, 280, packed, -.04, 8, village);
  strokes(0x6E4A3A, 3, 120, packed, 0, 7, village);
  const stone = [
    0xD8B07C, 0xC99B66, 0xE6C898, 0xAE7F57, 0xBFB0A0, 0xF1E6D0, 0xE7B455, 0xD08A72, //
  ];
  const shade = [
    0xA97C56, 0x9C7048, 0xB89268, 0x86604A, 0x8E8280, 0xC9BCA8, 0xAE7F3C, 0xA0604E, //
  ];
  final chips = <Offset>[], pale = <Offset>[];
  for (final (i, (l, r, a, b, foot, tone)) in _fronts.indexed) {
    patch(stone[tone], [(l, a), (r, b), (r, foot), (l, foot)]);
    // The shade a wall throws at one end, and under the lip of the roof.
    final side = min(7.0, (r - l) * .14);
    patch(shade[tone], [(l, a), (l + side, a), (l + side, foot), (l, foot)]);
    patch(shade[tone], [(l, a), (r, b), (r, b + 1.9), (l, a + 1.9)]);
    // The flat earth roof, a pale lip that is the street of the row above.
    patch(i % 4 == 3 ? 0xD3C6B2 : 0xF4E1B4, [
      (l - 2, a - 1.7),
      (l + 4, a - 2.7),
      (r + 1, b - 2.7),
      (r + 2, b - 1.3),
      (r + 2, b), //
      (l - 2, a),
    ]);
    for (var k = 0; k < (r - l) * (foot - a) / 42; k++) {
      final x = l + side + random.nextDouble() * max(1, r - l - side - 3);
      final y = max(a, b) + 3 + random.nextDouble() * max(1, foot - a - 4);
      (k.isEven ? chips : pale).addAll([Offset(x, y), Offset(x + 2.4, y)]);
    }
  }
  canvas
    ..drawPoints(PointMode.lines, chips, lineOf(0xA8794E, .9))
    ..drawPoints(PointMode.lines, pale, lineOf(0xEED3A2, .9));

  // The long roofs seen from above, below the last row.
  for (final (roof, wall, tone) in const <(_Points, _Points, int)>[
    (
      [(1010, 425), (1030, 424), (1090, 431), (1084, 434), (1042, 431)],
      [(1011, 426), (1042, 431), (1085, 434), (1085, 446), (1046, 458), (1011, 446)],
      3,
    ),
    (
      [(1058, 448), (1078, 447), (1216, 458), (1214, 463), (1180, 461), (1116, 453)],
      [(1060, 449), (1116, 453), (1180, 461), (1212, 463), (1212, 478), (1060, 474)],
      0,
    ),
    (
      [(1241, 446), (1256, 444), (1420, 452), (1420, 456), (1242, 449)],
      [(1242, 448), (1420, 455), (1420, 488), (1242, 484)],
      0,
    ),
    (
      [(1101, 503), (1118, 502), (1162, 507), (1160, 512), (1126, 508)],
      [(1102, 504), (1160, 511), (1160, 522), (1102, 518)],
      3,
    ),
    (
      [(505, 516), (538, 514), (574, 525), (558, 527), (540, 525)],
      [(508, 517), (540, 525), (560, 526), (562, 540), (532, 542), (508, 532)],
      1,
    ),
    (
      [(441, 537), (470, 533), (483, 544), (459, 546)],
      [(441, 538), (459, 546), (481, 544), (480, 560), (458, 560), (441, 554)],
      1,
    ),
    (
      [(596, 536), (620, 534), (658, 542), (640, 545), (600, 542)],
      [(598, 541), (640, 545), (656, 543), (654, 556), (598, 554)],
      1,
    ),
    (
      [(269, 552), (300, 547), (322, 551), (284, 556)],
      [(270, 553), (284, 556), (320, 551), (318, 570), (284, 576), (270, 570)],
      0,
    ),
    (
      [(312, 563), (340, 560), (342, 571), (326, 574)],
      [(312, 564), (326, 574), (342, 571), (340, 582), (326, 584)],
      5,
    ),
    (
      [(260, 590), (290, 584), (312, 594), (282, 592)],
      [(260, 591), (282, 592), (312, 596), (310, 622), (270, 616)],
      0,
    ),
  ]) {
    patch(stone[tone], wall);
    patch(0x7A5648, [for (final (x, y) in roof) (x, y + 2.4)]);
    patch(0xCFC3B4, roof);
  }
  patch(0x6E5148, const [(1011, 427), (1042, 432), (1042, 456), (1011, 446)]);

  _mosque(canvas);

  // The house that is still a concrete frame, high in the village, and the one below it.
  for (final (l, r, top, floor, foot) in const [
    (720.0, 765.0, 297.0, 309.0, 320.0), (493.0, 535.0, 406.0, 417.0, 430.0), //
  ]) {
    canvas
      ..drawRect(Rect.fromLTRB(l, top, r, foot), fillOf(0x33262C))
      ..drawRect(Rect.fromLTRB(l - 4, top - 2.4, r + 5, top), fillOf(0xCDB48C))
      ..drawRect(Rect.fromLTRB(l - 1, floor, r + 1, floor + 1.8), fillOf(0xB59A7A));
    for (var k = 0; k < 5; k++) {
      canvas.drawLine(
        Offset(l + 1 + k * (r - l - 2) / 4, top),
        Offset(l + 1 + k * (r - l - 2) / 4, foot),
        lineOf(0xA78C70, k == 0 ? 2.4 : 1.5),
      );
    }
  }

  // Doors, windows and porches in the blue and green of Hewraman.
  const paint = [0x1C72CE, 0x159A69, 0x3B2A2E, 0xF8F0DE, 0xB8402F, 0xE9CC94];
  final frames = Path(), bars = <Offset>[];
  final panes = [for (final _ in paint) Path()];
  for (final (i, list) in _windows.indexed) {
    for (final (x, y) in list) {
      final pane = Rect.fromLTWH(x - 2.1, y + .6, 4.2, 6);
      if (i != 2) frames.addRect(pane.inflate(.7));
      panes[i].addRect(pane);
      if (i != 2) bars.addAll([Offset(x, y + .6), Offset(x, y + 6.6)]);
    }
  }
  for (final (x, y, w, h, i) in _bays) {
    panes[i].addRect(Rect.fromLTWH(x, y, w, h));
    if (i < 2) {
      frames.addRect(Rect.fromLTWH(x, y, w, h).inflate(.7));
      bars.addAll([Offset(x + w / 2, y), Offset(x + w / 2, y + h)]);
    }
  }
  canvas.drawPath(frames, fillOf(0xF0DDB4));
  for (final (i, path) in panes.indexed) {
    canvas.drawPath(path, fillOf(paint[i]));
  }
  canvas.drawPoints(PointMode.lines, bars, lineOf(0x24444E, .7));
  for (final (l, r, top, foot, i) in _porches) {
    canvas.drawRect(Rect.fromLTRB(l, top, r, foot), fillOf(0x4A3438));
    final line = lineOf(paint[i], 1.4), thin = lineOf(paint[i], .7);
    final rail = foot - (foot - top) * .36;
    canvas
      ..drawLine(Offset(l, top), Offset(r, top), line)
      ..drawLine(Offset(l, rail), Offset(r, rail), line)
      ..drawLine(Offset(l, foot), Offset(r, foot), line);
    final posts = max(2, (r - l) ~/ 9);
    for (var k = 0; k <= posts; k++) {
      final x = l + (r - l) * k / posts;
      canvas.drawLine(Offset(x, top), Offset(x, foot), line);
    }
    for (var x = l + 1.8; x < r; x += 1.8) {
      canvas.drawLine(Offset(x, rail), Offset(x, foot), thin);
    }
  }
  for (final (x, y) in const [
    (1073.0, 453.0), (1115.0, 457.0), (1073.0, 468.0), (1285.0, 472.0), //
  ]) {
    canvas.drawRect(Rect.fromLTWH(x - 3, y, 6, 9), fillOf(paint[0]));
  }
  for (final (x, y) in const [(1140.0, 459.0), (1160.0, 461.0), (1181.0, 464.0)]) {
    canvas.drawRect(Rect.fromLTWH(x - 3.6, y, 7.2, 8), fillOf(paint[1]));
  }
  for (final (x, y, w) in const [
    (1254.0, 452.0, 12.0),
    (1278.0, 452.0, 18.0),
    (1340.0, 456.0, 14.0),
  ]) {
    canvas.drawRect(Rect.fromLTWH(x, y, w, 12), fillOf(paint[3]));
    for (var k = 1; k < 5; k++) {
      canvas.drawLine(
        Offset(x + w * k / 5, y),
        Offset(x + w * k / 5, y + 12),
        lineOf(0x7D6A62, 1),
      );
    }
  }
  for (final (x, y) in const [
    (511.0, 520.0),
    (520.0, 523.0),
    (531.0, 526.0),
    (520.0, 533.0),
  ]) {
    canvas.drawRect(Rect.fromLTWH(x - 2, y, 4, 6), fillOf(paint[3]));
  }
  // White dishes and water tanks, and people out on the roofs.
  for (final (x, y) in const [
    (612.0, 404.0),
    (690.0, 305.0),
    (546.0, 372.0),
    (632.0, 353.0),
    (764.0, 239.0),
    (830.0, 241.0), //
    (735.0, 335.0), (916.0, 418.0), (1134.0, 284.0), (1152.0, 283.0), (1171.0, 331.0),
  ]) {
    canvas.drawArc(
      Rect.fromCircle(center: Offset(x, y - 3), radius: 3.4),
      2,
      pi,
      true,
      fillOf(0xF8F0DE),
    );
  }
  for (final (i, (x, y)) in const [
    (1202.0, 210.0), (1206.0, 209.0), (1118.0, 277.0), (1030.0, 221.0), (940.0, 235.0), //
    (946.0, 235.0),
    (890.0, 274.0),
    (780.0, 262.0),
    (820.0, 335.0),
    (826.0, 335.0),
    (700.0, 336.0),
    (668.0, 366.0), (900.0, 371.0), (908.0, 371.0), (1060.0, 323.0), (1210.0, 334.0),
    (1217.0, 334.0), (1190.0, 416.0), (860.0, 432.0), (640.0, 405.0), (1100.0, 387.0),
  ].indexed) {
    canvas
      ..drawRRect(
        RRect.fromLTRBR(x - 1.5, y - 6.4, x + 1.5, y, const Radius.circular(1.2)),
        fillOf(const [0x2C3A5C, 0xB8402F, 0x4B3A34, 0x1F6A5C, 0xE9CC94][i % 5]),
      )
      ..drawCircle(Offset(x, y - 7.6), 1.5, fillOf(0x2A2024));
  }

  // The paths, dry walls and gullies of the slope under the village.
  final track = lineOf(0xF3D08A, 3);
  canvas
    ..drawPath(
      Path()
        ..moveTo(470, 522)
        ..quadraticBezierTo(520, 548, 600, 590)
        ..quadraticBezierTo(690, 612, 760, 606)
        ..quadraticBezierTo(850, 612, 905, 570),
      track,
    )
    ..drawPath(
      Path()
        ..moveTo(986, 458)
        ..lineTo(976, 482)
        ..lineTo(958, 500)
        ..lineTo(948, 524)
        ..lineTo(930, 540)
        ..lineTo(918, 566)
        ..lineTo(900, 586)
        ..lineTo(906, 562)
        ..lineTo(914, 540)
        ..lineTo(928, 518)
        ..lineTo(938, 496)
        ..lineTo(958, 478)
        ..close(),
      fillOf(0xC2A07A),
    )
    ..drawPath(
      Path()
        ..moveTo(920, 640)
        ..quadraticBezierTo(1080, 618, 1420, 640),
      track,
    )
    ..drawPath(
      Path()
        ..moveTo(1204, 486)
        ..lineTo(1420, 494),
      lineOf(0xB98650, 11),
    );
  strokes(0xF0D29C, 1.6, 90, const Rect.fromLTRB(1204, 482, 1420, 498), 0, 6);
  strokes(0x8E6242, 1.2, 70, const Rect.fromLTRB(1204, 482, 1420, 498), 0, 6);
  strokes(0xE6D0AC, 2.4, 60, const Rect.fromLTRB(900, 470, 985, 580), .3, 5);
  strokes(0x8E6242, 1.8, 60, const Rect.fromLTRB(900, 470, 985, 580), .3, 5);
  for (final (x, y, w) in const [
    (668.0, 520.0, 54.0),
    (640.0, 536.0, 60.0),
    (930.0, 500.0, 70.0),
    (1040.0, 512.0, 60.0), //
    (1090.0, 566.0, 90.0),
    (960.0, 590.0, 110.0),
    (1080.0, 480.0, 90.0),
    (760.0, 590.0, 70.0),
    (1240.0, 524.0, 110.0),
    (520.0, 578.0, 60.0),
    (1250.0, 408.0, 60.0),
    (1110.0, 408.0, 44.0),
  ]) {
    canvas.drawPath(
      Path()
        ..moveTo(x, y)
        ..quadraticBezierTo(x + w * .5, y + 6, x + w, y - 1)
        ..lineTo(x + w - 3, y + 4)
        ..quadraticBezierTo(x + w * .5, y + 11, x + 4, y + 5)
        ..close(),
      fillOf(0xB07838),
    );
  }

  for (final (x, y, r) in _trees) {
    _crown(canvas, random, x, y, r);
  }
  // Poles of the village street.
  for (final (x, y0, y1) in const [
    (843.0, 455.0, 482.0),
    (988.0, 478.0, 512.0),
    (1000.0, 478.0, 512.0),
    (928.0, 460.0, 480.0), //
    (1254.0, 470.0, 440.0), (501.0, 450.0, 475.0), (546.0, 540.0, 566.0),
  ]) {
    canvas.drawLine(Offset(x, y0), Offset(x, y1), lineOf(0x5A4038, 1.5));
  }
  // A shepherd brings his goats home along the path.
  for (final (i, x) in const [812.0, 800.0, 789.0, 779.0, 766.0, 754.0, 745.0].indexed) {
    final y = 606 + (i.isEven ? 0.0 : 3.0);
    final coat = fillOf(const [0x33262C, 0xF3E2BC, 0x5A3A2E][i % 3]);
    final leg = Paint()
      ..color = coat.color
      ..strokeWidth = 1.1;
    canvas
      ..drawOval(Rect.fromLTWH(x - 5, y - 8, 10, 5.4), coat)
      ..drawOval(Rect.fromLTWH(x + 3.4, y - 11, 4, 3.6), coat)
      ..drawLine(Offset(x + 5, y - 10), Offset(x + 3.4, y - 13), leg)
      ..drawLine(Offset(x - 3.6, y - 4), Offset(x - 3.8, y), leg)
      ..drawLine(Offset(x - 1.6, y - 4), Offset(x - 1.2, y), leg)
      ..drawLine(Offset(x + 2, y - 4), Offset(x + 1.6, y), leg)
      ..drawLine(Offset(x + 3.8, y - 4), Offset(x + 4.2, y), leg);
  }
  canvas
    ..drawPath(
      polygon(const [
        (727, 607),
        (725.6, 597),
        (727, 589),
        (733, 589),
        (735, 597),
        (734, 607),
        (731, 607), //
        (730.4, 600), (729.6, 607),
      ]),
      fillOf(0x5C463C),
    )
    ..drawRect(const Rect.fromLTRB(726.4, 595, 734.2, 597.4), fillOf(0xB8402F))
    ..drawCircle(const Offset(730, 586.4), 2.5, fillOf(0xC98A62))
    ..drawOval(const Rect.fromLTRB(727, 582.4, 733.2, 586), fillOf(0x2A2024))
    ..drawLine(const Offset(737, 586), const Offset(739, 607), lineOf(0x5A4038, 1.2))
    ..restore();
}
