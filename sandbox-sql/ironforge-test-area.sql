-- Ironforge test area for the mango-4ever sandbox: a training dummy and three vendors (weapons, armor, rogue supplies)
-- in the middle of the Commons (map 0). Safe to run on every database start (it deletes and re-creates its own rows).
-- Entries 91000-91003 and spawn guids 9100000-9100003 are reserved for it.

DELETE FROM `creature` WHERE `guid` BETWEEN 9100000 AND 9100003;
DELETE FROM `npc_vendor` WHERE `entry` IN (91001, 91002, 91003);
DELETE FROM `creature_template` WHERE `entry` BETWEEN 91000 AND 91003;

-- Training dummy: copy of "Unkillable Test Dummy 63 Warrior" (14831): level 63 boss, never fights back, never moves,
-- stays at 1 HP so it cannot die, and drops anyone who stops hitting it. Its script is custom_npc_training_dummy.
DROP TEMPORARY TABLE IF EXISTS `tmp_dummy`;
CREATE TEMPORARY TABLE `tmp_dummy` AS
    SELECT * FROM `creature_template` WHERE `entry` = 14831 AND `patch` <= 10 ORDER BY `patch` DESC LIMIT 1;
UPDATE `tmp_dummy` SET `entry` = 91000, `patch` = 0, `name` = 'Training Dummy', `subname` = 'Hit me';
INSERT INTO `creature_template` SELECT * FROM `tmp_dummy`;
DROP TEMPORARY TABLE `tmp_dummy`;

-- Vendors: copy of the Ironforge NPC at (-4925.1, -947.7), made into a plain vendor with no gossip, training or script.
DROP TEMPORARY TABLE IF EXISTS `tmp_vendor`;
CREATE TEMPORARY TABLE `tmp_vendor` AS
    SELECT t.* FROM `creature_template` t
    JOIN `creature` c ON c.`id` = t.`entry`
    WHERE c.`map` = 0 AND ABS(c.`position_x` + 4925.1) < 1 AND ABS(c.`position_y` + 947.7) < 1
      AND t.`patch` <= 10 ORDER BY t.`patch` DESC LIMIT 1;
UPDATE `tmp_vendor` SET `patch` = 0, `npc_flags` = 4, `gossip_menu_id` = 0, `trainer_type` = 0, `trainer_spell` = 0,
    `trainer_class` = 0, `trainer_race` = 0, `trainer_id` = 0, `vendor_id` = 0, `loot_id` = 0, `pickpocket_loot_id` = 0,
    `skinning_loot_id` = 0, `gold_min` = 0, `gold_max` = 0, `ai_name` = '', `script_name` = '';
UPDATE `tmp_vendor` SET `entry` = 91001, `name` = 'Weapon Vendor', `subname` = 'Endgame weapons';
INSERT INTO `creature_template` SELECT * FROM `tmp_vendor`;
UPDATE `tmp_vendor` SET `entry` = 91002, `name` = 'Armor Vendor', `subname` = 'Endgame armor and sets';
INSERT INTO `creature_template` SELECT * FROM `tmp_vendor`;
UPDATE `tmp_vendor` SET `entry` = 91003, `name` = 'Rogue Supplier', `subname` = 'Poisons and consumables';
INSERT INTO `creature_template` SELECT * FROM `tmp_vendor`;
DROP TEMPORARY TABLE `tmp_vendor`;

-- Stock (unlimited: maxcount 0, incrtime 0). Items cost their normal price: give a test character gold with
-- `.modify money 1000000000` (100,000 gold). At most 128 items per vendor.
-- 91001 Weapon Vendor
-- Daggers: 22802, 21126, 22804, 23044, 21244, 18838, 18840, 18816, 21522, 19346, 20578, 18805, 21404, 17071, 19859, 21802
-- Swords: 23054, 23577, 22807, 22806, 23014, 19019, 12584, 16345
-- Maces: 22808, 23221, 21268
-- Fist weapons: 23242, 18843, 18844, 18847
-- Ranged: 22811, 22812, 23557, 22810, 18835, 18833, 18837, 18836, 21135, 13173
INSERT INTO `npc_vendor` (`entry`, `slot`, `item`, `maxcount`, `incrtime`, `itemflags`, `condition_id`) VALUES
    (91001, 1, 22802, 0, 0, 0, 0),
    (91001, 2, 21126, 0, 0, 0, 0),
    (91001, 3, 22804, 0, 0, 0, 0),
    (91001, 4, 23044, 0, 0, 0, 0),
    (91001, 5, 21244, 0, 0, 0, 0),
    (91001, 6, 18838, 0, 0, 0, 0),
    (91001, 7, 18840, 0, 0, 0, 0),
    (91001, 8, 18816, 0, 0, 0, 0),
    (91001, 9, 21522, 0, 0, 0, 0),
    (91001, 10, 19346, 0, 0, 0, 0),
    (91001, 11, 20578, 0, 0, 0, 0),
    (91001, 12, 18805, 0, 0, 0, 0),
    (91001, 13, 21404, 0, 0, 0, 0),
    (91001, 14, 17071, 0, 0, 0, 0),
    (91001, 15, 19859, 0, 0, 0, 0),
    (91001, 16, 21802, 0, 0, 0, 0),
    (91001, 17, 23054, 0, 0, 0, 0),
    (91001, 18, 23577, 0, 0, 0, 0),
    (91001, 19, 22807, 0, 0, 0, 0),
    (91001, 20, 22806, 0, 0, 0, 0),
    (91001, 21, 23014, 0, 0, 0, 0),
    (91001, 22, 19019, 0, 0, 0, 0),
    (91001, 23, 12584, 0, 0, 0, 0),
    (91001, 24, 16345, 0, 0, 0, 0),
    (91001, 25, 22808, 0, 0, 0, 0),
    (91001, 26, 23221, 0, 0, 0, 0),
    (91001, 27, 21268, 0, 0, 0, 0),
    (91001, 28, 23242, 0, 0, 0, 0),
    (91001, 29, 18843, 0, 0, 0, 0),
    (91001, 30, 18844, 0, 0, 0, 0),
    (91001, 31, 18847, 0, 0, 0, 0),
    (91001, 32, 22811, 0, 0, 0, 0),
    (91001, 33, 22812, 0, 0, 0, 0),
    (91001, 34, 23557, 0, 0, 0, 0),
    (91001, 35, 22810, 0, 0, 0, 0),
    (91001, 36, 18835, 0, 0, 0, 0),
    (91001, 37, 18833, 0, 0, 0, 0),
    (91001, 38, 18837, 0, 0, 0, 0),
    (91001, 39, 18836, 0, 0, 0, 0),
    (91001, 40, 21135, 0, 0, 0, 0),
    (91001, 41, 13173, 0, 0, 0, 0);

-- 91002 Armor Vendor
-- Shadowcraft (tier 0): 16707, 16708, 16721, 16713, 16709, 16711, 16710, 16712
-- Darkmantle (tier 0.5): 22005, 22008, 22009, 22002, 22007, 22003, 22004, 22006
-- Nightslayer (tier 1): 16821, 16823, 16820, 16827, 16822, 16824, 16825, 16826
-- Bloodfang (tier 2): 16908, 16832, 16905, 16910, 16909, 16906, 16911, 16907
-- Bonescythe (tier 3): 22478, 22479, 22476, 22482, 22477, 22480, 22483, 22481, 23060
-- Deathdealer (AQ40): 21360, 21361, 21364, 21362
-- Other armor: 23020, 22941, 23226, 21586, 21609, 23071, 23073, 19381, 21594, 21602, 21605, 22662, 21596, 23041, 23045, 23053, 23057
INSERT INTO `npc_vendor` (`entry`, `slot`, `item`, `maxcount`, `incrtime`, `itemflags`, `condition_id`) VALUES
    (91002, 1, 16707, 0, 0, 0, 0),
    (91002, 2, 16708, 0, 0, 0, 0),
    (91002, 3, 16721, 0, 0, 0, 0),
    (91002, 4, 16713, 0, 0, 0, 0),
    (91002, 5, 16709, 0, 0, 0, 0),
    (91002, 6, 16711, 0, 0, 0, 0),
    (91002, 7, 16710, 0, 0, 0, 0),
    (91002, 8, 16712, 0, 0, 0, 0),
    (91002, 9, 22005, 0, 0, 0, 0),
    (91002, 10, 22008, 0, 0, 0, 0),
    (91002, 11, 22009, 0, 0, 0, 0),
    (91002, 12, 22002, 0, 0, 0, 0),
    (91002, 13, 22007, 0, 0, 0, 0),
    (91002, 14, 22003, 0, 0, 0, 0),
    (91002, 15, 22004, 0, 0, 0, 0),
    (91002, 16, 22006, 0, 0, 0, 0),
    (91002, 17, 16821, 0, 0, 0, 0),
    (91002, 18, 16823, 0, 0, 0, 0),
    (91002, 19, 16820, 0, 0, 0, 0),
    (91002, 20, 16827, 0, 0, 0, 0),
    (91002, 21, 16822, 0, 0, 0, 0),
    (91002, 22, 16824, 0, 0, 0, 0),
    (91002, 23, 16825, 0, 0, 0, 0),
    (91002, 24, 16826, 0, 0, 0, 0),
    (91002, 25, 16908, 0, 0, 0, 0),
    (91002, 26, 16832, 0, 0, 0, 0),
    (91002, 27, 16905, 0, 0, 0, 0),
    (91002, 28, 16910, 0, 0, 0, 0),
    (91002, 29, 16909, 0, 0, 0, 0),
    (91002, 30, 16906, 0, 0, 0, 0),
    (91002, 31, 16911, 0, 0, 0, 0),
    (91002, 32, 16907, 0, 0, 0, 0),
    (91002, 33, 22478, 0, 0, 0, 0),
    (91002, 34, 22479, 0, 0, 0, 0),
    (91002, 35, 22476, 0, 0, 0, 0),
    (91002, 36, 22482, 0, 0, 0, 0),
    (91002, 37, 22477, 0, 0, 0, 0),
    (91002, 38, 22480, 0, 0, 0, 0),
    (91002, 39, 22483, 0, 0, 0, 0),
    (91002, 40, 22481, 0, 0, 0, 0),
    (91002, 41, 23060, 0, 0, 0, 0),
    (91002, 42, 21360, 0, 0, 0, 0),
    (91002, 43, 21361, 0, 0, 0, 0),
    (91002, 44, 21364, 0, 0, 0, 0),
    (91002, 45, 21362, 0, 0, 0, 0),
    (91002, 46, 23020, 0, 0, 0, 0),
    (91002, 47, 22941, 0, 0, 0, 0),
    (91002, 48, 23226, 0, 0, 0, 0),
    (91002, 49, 21586, 0, 0, 0, 0),
    (91002, 50, 21609, 0, 0, 0, 0),
    (91002, 51, 23071, 0, 0, 0, 0),
    (91002, 52, 23073, 0, 0, 0, 0),
    (91002, 53, 19381, 0, 0, 0, 0),
    (91002, 54, 21594, 0, 0, 0, 0),
    (91002, 55, 21602, 0, 0, 0, 0),
    (91002, 56, 21605, 0, 0, 0, 0),
    (91002, 57, 22662, 0, 0, 0, 0),
    (91002, 58, 21596, 0, 0, 0, 0),
    (91002, 59, 23041, 0, 0, 0, 0),
    (91002, 60, 23045, 0, 0, 0, 0),
    (91002, 61, 23053, 0, 0, 0, 0),
    (91002, 62, 23057, 0, 0, 0, 0);

-- 91003 Rogue Supplier
-- Poisons: 8928, 8927, 20844, 8985, 3776, 10922, 9186, 5530, 5140
-- Elixirs, potions and food: 7676, 13452, 9187, 9206, 12451, 12460, 12820, 13446, 5634, 2459, 13928, 20452
-- Bandages and stones: 14530, 12404, 18262
INSERT INTO `npc_vendor` (`entry`, `slot`, `item`, `maxcount`, `incrtime`, `itemflags`, `condition_id`) VALUES
    (91003, 1, 8928, 0, 0, 0, 0),
    (91003, 2, 8927, 0, 0, 0, 0),
    (91003, 3, 20844, 0, 0, 0, 0),
    (91003, 4, 8985, 0, 0, 0, 0),
    (91003, 5, 3776, 0, 0, 0, 0),
    (91003, 6, 10922, 0, 0, 0, 0),
    (91003, 7, 9186, 0, 0, 0, 0),
    (91003, 8, 5530, 0, 0, 0, 0),
    (91003, 9, 5140, 0, 0, 0, 0),
    (91003, 10, 7676, 0, 0, 0, 0),
    (91003, 11, 13452, 0, 0, 0, 0),
    (91003, 12, 9187, 0, 0, 0, 0),
    (91003, 13, 9206, 0, 0, 0, 0),
    (91003, 14, 12451, 0, 0, 0, 0),
    (91003, 15, 12460, 0, 0, 0, 0),
    (91003, 16, 12820, 0, 0, 0, 0),
    (91003, 17, 13446, 0, 0, 0, 0),
    (91003, 18, 5634, 0, 0, 0, 0),
    (91003, 19, 2459, 0, 0, 0, 0),
    (91003, 20, 13928, 0, 0, 0, 0),
    (91003, 21, 20452, 0, 0, 0, 0),
    (91003, 22, 14530, 0, 0, 0, 0),
    (91003, 23, 12404, 0, 0, 0, 0),
    (91003, 24, 18262, 0, 0, 0, 0);

-- Spawns in the Commons (-4912, -940 is the open centre): the dummy in the middle, vendors beside it facing it.
-- Z 501.6 is the floor level from nearby spawns; check with `.gps` in game and adjust if anything floats or sinks.
INSERT INTO `creature` (`guid`, `id`, `map`, `position_x`, `position_y`, `position_z`, `orientation`, `spawntimesecsmin`,
    `spawntimesecsmax`, `wander_distance`, `health_percent`, `mana_percent`, `movement_type`, `spawn_flags`, `patch_min`, `patch_max`) VALUES
    (9100000, 91000, 0, -4912.0, -940.0, 501.6, 0.0, 300, 300, 0, 100, 100, 0, 0, 0, 10),
    (9100001, 91001, 0, -4904.0, -932.0, 501.6, 3.93, 300, 300, 0, 100, 100, 0, 0, 0, 10),
    (9100002, 91002, 0, -4918.0, -928.0, 501.6, 5.50, 300, 300, 0, 100, 100, 0, 0, 0, 10),
    (9100003, 91003, 0, -4904.0, -948.0, 501.6, 2.36, 300, 300, 0, 100, 100, 0, 0, 0, 10);
