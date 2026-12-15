-- ATD gameplay library. Includes the supplied C1E3Idle, NorthSpeed3, RaidHard3, RaidHard4 and RaidNormal3 gameplays.
-- Usernames (Player.Name), case-insensitive: I -> P1, V -> P2, S -> P3.
-- JSON is gameplay data; its settings are not applied to the player's configuration.
-- AutoFarm calls this in module mode. Running it directly imports into an open
-- AutoFarm UI or queues the matching payload until AutoFarm opens.
local mode = ...
local Catalog = { SchemaVersion = 1 }
local HttpService = game:GetService("HttpService")
local roles = { I = 1, V = 2, S = 3 }

-- Future entries must declare both their playerSlot and usernamePrefix.
local entries = {
	{ id = "C1E3Idle_P1", playerSlot = 1, usernamePrefix = "I", revision = 1, json = [==[
{
 "settings": {
  "asapPlayback": true,
  "autoSkills": true,
  "autoSkipWave": true,
  "skipDelay": 0.5,
  "autoSpeed": 2,
  "autoReady": true,
  "bossAutoSellEnabled": false,
  "selectedGameplay": "C1E3Idle_P1"
 },
 "gameplays": {
  "C1E3Idle_P1": {
   "map": "Chapter 1",
   "difficulty": "Expert",
   "waves": 40,
   "label": "C1E3Idle_P1",
   "baseTime": 434.6603,
   "recordedAt": 1797240128,
   "towers": {
    "Orvann": 3,
    "Dr. Omega": 3,
    "Galahad": 4,
    "Saint (Fallen)": 2,
    "Poseidon (Lord)": 4
   },
   "steps": [
    {
     "type": "Place",
     "t": 0.0,
     "preWave": true,
     "towerName": "Orvann",
     "seqId": 6,
     "x": 37.940773010253906,
     "y": -0.015,
     "z": -7.558250427246094,
     "wave": 0
    },
    {
     "type": "Place",
     "t": 6.1148,
     "preWave": false,
     "towerName": "Dr. Omega",
     "seqId": 1,
     "x": 3.9407730102539062,
     "y": -0.015,
     "z": 12.441749572753906,
     "wave": 2
    },
    {
     "type": "Place",
     "t": 19.0658,
     "preWave": false,
     "towerName": "Dr. Omega",
     "seqId": 2,
     "x": 0.9407730102539062,
     "y": -0.015,
     "z": 12.441749572753906,
     "wave": 4
    },
    {
     "type": "Place",
     "t": 28.6309,
     "preWave": false,
     "towerName": "Dr. Omega",
     "seqId": 3,
     "x": 6.940773010253906,
     "y": -0.015,
     "z": 14.441749572753906,
     "wave": 5
    },
    {
     "type": "Place",
     "t": 32.9907,
     "preWave": false,
     "towerName": "Orvann",
     "seqId": 4,
     "x": -26.059226989746094,
     "y": -0.015,
     "z": 8.441749572753906,
     "wave": 5
    },
    {
     "type": "Place",
     "t": 40.1326,
     "preWave": false,
     "towerName": "Orvann",
     "seqId": 5,
     "x": -8.059226989746094,
     "y": -0.015,
     "z": 6.441749572753906,
     "wave": 6
    },
    {
     "type": "Upgrade",
     "t": 40.769,
     "preWave": false,
     "towerName": "Orvann",
     "seqId": 4,
     "wave": 6,
     "toLevel": 1
    },
    {
     "type": "Upgrade",
     "t": 50.0922,
     "preWave": false,
     "towerName": "Orvann",
     "seqId": 5,
     "wave": 7,
     "toLevel": 1
    },
    {
     "type": "Upgrade",
     "t": 50.7092,
     "preWave": false,
     "towerName": "Orvann",
     "seqId": 6,
     "wave": 7,
     "toLevel": 1
    },
    {
     "type": "Upgrade",
     "t": 56.6685,
     "preWave": false,
     "towerName": "Orvann",
     "seqId": 5,
     "wave": 7,
     "toLevel": 2
    },
    {
     "type": "Upgrade",
     "t": 60.59,
     "preWave": false,
     "towerName": "Orvann",
     "seqId": 4,
     "wave": 8,
     "toLevel": 2
    },
    {
     "type": "Place",
     "t": 63.5382,
     "preWave": false,
     "towerName": "Galahad",
     "seqId": 10,
     "x": -7.559226989746094,
     "y": -0.015,
     "z": 42.941749572753906,
     "wave": 8
    },
    {
     "type": "Upgrade",
     "t": 69.5466,
     "preWave": false,
     "towerName": "Orvann",
     "seqId": 6,
     "wave": 9,
     "toLevel": 2
    },
    {
     "type": "Upgrade",
     "t": 74.0553,
     "preWave": false,
     "towerName": "Orvann",
     "seqId": 4,
     "wave": 9,
     "toLevel": 3
    },
    {
     "type": "Upgrade",
     "t": 78.5507,
     "preWave": false,
     "towerName": "Dr. Omega",
     "seqId": 3,
     "wave": 10,
     "toLevel": 1
    },
    {
     "type": "Upgrade",
     "t": 79.112,
     "preWave": false,
     "towerName": "Orvann",
     "seqId": 5,
     "wave": 10,
     "toLevel": 3
    },
    {
     "type": "Upgrade",
     "t": 99.7757,
     "preWave": false,
     "towerName": "Orvann",
     "seqId": 6,
     "wave": 11,
     "toLevel": 3
    },
    {
     "type": "Upgrade",
     "t": 116.5753,
     "preWave": false,
     "towerName": "Orvann",
     "seqId": 4,
     "wave": 11,
     "toLevel": 4
    },
    {
     "type": "Upgrade",
     "t": 120.7288,
     "preWave": false,
     "towerName": "Dr. Omega",
     "seqId": 2,
     "wave": 12,
     "toLevel": 1
    },
    {
     "type": "Upgrade",
     "t": 121.3254,
     "preWave": false,
     "towerName": "Orvann",
     "seqId": 5,
     "wave": 12,
     "toLevel": 4
    },
    {
     "type": "Upgrade",
     "t": 130.3511,
     "preWave": false,
     "towerName": "Orvann",
     "seqId": 6,
     "wave": 13,
     "toLevel": 4
    },
    {
     "type": "Upgrade",
     "t": 139.3774,
     "preWave": false,
     "towerName": "Orvann",
     "seqId": 4,
     "wave": 14,
     "toLevel": 5
    },
    {
     "type": "Upgrade",
     "t": 149.8281,
     "preWave": false,
     "towerName": "Orvann",
     "seqId": 5,
     "wave": 15,
     "toLevel": 5
    },
    {
     "type": "Upgrade",
     "t": 150.4046,
     "preWave": false,
     "towerName": "Orvann",
     "seqId": 6,
     "wave": 15,
     "toLevel": 5
    },
    {
     "type": "Place",
     "t": 151.542,
     "preWave": false,
     "towerName": "Galahad",
     "seqId": 7,
     "x": -13.059226989746094,
     "y": -0.015,
     "z": 43.441749572753906,
     "wave": 15
    },
    {
     "type": "Upgrade",
     "t": 158.6832,
     "preWave": false,
     "towerName": "Dr. Omega",
     "seqId": 3,
     "wave": 15,
     "toLevel": 2
    },
    {
     "type": "Place",
     "t": 171.1173,
     "preWave": false,
     "towerName": "Galahad",
     "seqId": 8,
     "x": -18.059226989746094,
     "y": -0.015,
     "z": 34.441749572753906,
     "wave": 16
    },
    {
     "type": "Place",
     "t": 172.3058,
     "preWave": false,
     "towerName": "Galahad",
     "seqId": 9,
     "x": -13.059226989746094,
     "y": -0.015,
     "z": 40.441749572753906,
     "wave": 16
    },
    {
     "type": "Upgrade",
     "t": 172.8545,
     "preWave": false,
     "towerName": "Dr. Omega",
     "seqId": 1,
     "wave": 16,
     "toLevel": 1
    },
    {
     "type": "Place",
     "t": 173.9226,
     "preWave": false,
     "towerName": "Saint (Fallen)",
     "seqId": 11,
     "x": 10.940773010253906,
     "y": -0.015,
     "z": 11.441749572753906,
     "wave": 16
    },
    {
     "type": "Place",
     "t": 174.6598,
     "preWave": false,
     "towerName": "Saint (Fallen)",
     "seqId": 12,
     "x": 2.9407730102539062,
     "y": -0.015,
     "z": 19.441749572753906,
     "wave": 16
    },
    {
     "type": "Place",
     "t": 175.8469,
     "preWave": false,
     "towerName": "Poseidon (Lord)",
     "seqId": 13,
     "x": -0.05922698974609375,
     "y": -0.015,
     "z": 22.441749572753906,
     "wave": 16
    },
    {
     "type": "Place",
     "t": 176.6265,
     "preWave": false,
     "towerName": "Poseidon (Lord)",
     "seqId": 14,
     "x": 11.440773010253906,
     "y": -0.015,
     "z": 5.441749572753906,
     "wave": 16
    },
    {
     "type": "Place",
     "t": 177.475,
     "preWave": false,
     "towerName": "Poseidon (Lord)",
     "seqId": 15,
     "x": -15.059226989746094,
     "y": -0.015,
     "z": 31.441749572753906,
     "wave": 16
    },
    {
     "type": "Place",
     "t": 180.6857,
     "preWave": false,
     "towerName": "Poseidon (Lord)",
     "seqId": 16,
     "x": 7.940773010253906,
     "y": -0.015,
     "z": 3.4417495727539062,
     "wave": 17
    },
    {
     "type": "Upgrade",
     "t": 181.2394,
     "preWave": false,
     "towerName": "Dr. Omega",
     "seqId": 1,
     "wave": 17,
     "toLevel": 2
    },
    {
     "type": "Upgrade",
     "t": 181.8305,
     "preWave": false,
     "towerName": "Dr. Omega",
     "seqId": 2,
     "wave": 17,
     "toLevel": 2
    },
    {
     "type": "Upgrade",
     "t": 182.4644,
     "preWave": false,
     "towerName": "Galahad",
     "seqId": 7,
     "wave": 17,
     "toLevel": 1
    },
    {
     "type": "Upgrade",
     "t": 183.0909,
     "preWave": false,
     "towerName": "Galahad",
     "seqId": 8,
     "wave": 17,
     "toLevel": 1
    },
    {
     "type": "Upgrade",
     "t": 183.6842,
     "preWave": false,
     "towerName": "Galahad",
     "seqId": 9,
     "wave": 17,
     "toLevel": 1
    },
    {
     "type": "Upgrade",
     "t": 186.6604,
     "preWave": false,
     "towerName": "Galahad",
     "seqId": 10,
     "wave": 17,
     "toLevel": 1
    },
    {
     "type": "Upgrade",
     "t": 190.8493,
     "preWave": false,
     "towerName": "Poseidon (Lord)",
     "seqId": 13,
     "wave": 18,
     "toLevel": 1
    },
    {
     "type": "Upgrade",
     "t": 191.4186,
     "preWave": false,
     "towerName": "Poseidon (Lord)",
     "seqId": 14,
     "wave": 18,
     "toLevel": 1
    },
    {
     "type": "Upgrade",
     "t": 192.0593,
     "preWave": false,
     "towerName": "Poseidon (Lord)",
     "seqId": 15,
     "wave": 18,
     "toLevel": 1
    },
    {
     "type": "Upgrade",
     "t": 192.65,
     "preWave": false,
     "towerName": "Poseidon (Lord)",
     "seqId": 16,
     "wave": 18,
     "toLevel": 1
    },
    {
     "type": "Upgrade",
     "t": 193.2546,
     "preWave": false,
     "towerName": "Saint (Fallen)",
     "seqId": 11,
     "wave": 18,
     "toLevel": 1
    },
    {
     "type": "Upgrade",
     "t": 203.4188,
     "preWave": false,
     "towerName": "Saint (Fallen)",
     "seqId": 12,
     "wave": 19,
     "toLevel": 1
    },
    {
     "type": "Upgrade",
     "t": 203.9824,
     "preWave": false,
     "towerName": "Dr. Omega",
     "seqId": 1,
     "wave": 19,
     "toLevel": 3
    },
    {
     "type": "Upgrade",
     "t": 204.5702,
     "preWave": false,
     "towerName": "Dr. Omega",
     "seqId": 2,
     "wave": 19,
     "toLevel": 3
    },
    {
     "type": "Upgrade",
     "t": 205.1671,
     "preWave": false,
     "towerName": "Poseidon (Lord)",
     "seqId": 13,
     "wave": 19,
     "toLevel": 2
    },
    {
     "type": "Upgrade",
     "t": 212.6906,
     "preWave": false,
     "towerName": "Poseidon (Lord)",
     "seqId": 14,
     "wave": 20,
     "toLevel": 2
    },
    {
     "type": "Upgrade",
     "t": 213.328,
     "preWave": false,
     "towerName": "Poseidon (Lord)",
     "seqId": 15,
     "wave": 20,
     "toLevel": 2
    },
    {
     "type": "Upgrade",
     "t": 213.8842,
     "preWave": false,
     "towerName": "Poseidon (Lord)",
     "seqId": 16,
     "wave": 20,
     "toLevel": 2
    },
    {
     "type": "Upgrade",
     "t": 222.9238,
     "preWave": false,
     "towerName": "Saint (Fallen)",
     "seqId": 11,
     "wave": 20,
     "toLevel": 2
    },
    {
     "type": "Upgrade",
     "t": 234.0665,
     "preWave": false,
     "towerName": "Saint (Fallen)",
     "seqId": 12,
     "wave": 21,
     "toLevel": 2
    },
    {
     "type": "Upgrade",
     "t": 234.7256,
     "preWave": false,
     "towerName": "Galahad",
     "seqId": 7,
     "wave": 21,
     "toLevel": 2
    },
    {
     "type": "Upgrade",
     "t": 243.0733,
     "preWave": false,
     "towerName": "Galahad",
     "seqId": 8,
     "wave": 22,
     "toLevel": 2
    },
    {
     "type": "Upgrade",
     "t": 243.6725,
     "preWave": false,
     "towerName": "Galahad",
     "seqId": 9,
     "wave": 22,
     "toLevel": 2
    },
    {
     "type": "Upgrade",
     "t": 244.3262,
     "preWave": false,
     "towerName": "Galahad",
     "seqId": 10,
     "wave": 22,
     "toLevel": 2
    },
    {
     "type": "Upgrade",
     "t": 253.3799,
     "preWave": false,
     "towerName": "Saint (Fallen)",
     "seqId": 11,
     "wave": 23,
     "toLevel": 3
    },
    {
     "type": "Upgrade",
     "t": 253.9927,
     "preWave": false,
     "towerName": "Saint (Fallen)",
     "seqId": 12,
     "wave": 23,
     "toLevel": 3
    },
    {
     "type": "Upgrade",
     "t": 254.5347,
     "preWave": false,
     "towerName": "Dr. Omega",
     "seqId": 1,
     "wave": 23,
     "toLevel": 4
    },
    {
     "type": "Upgrade",
     "t": 262.98,
     "preWave": false,
     "towerName": "Dr. Omega",
     "seqId": 2,
     "wave": 24,
     "toLevel": 4
    },
    {
     "type": "Upgrade",
     "t": 263.5685,
     "preWave": false,
     "towerName": "Poseidon (Lord)",
     "seqId": 13,
     "wave": 24,
     "toLevel": 3
    },
    {
     "type": "Upgrade",
     "t": 270.4621,
     "preWave": false,
     "towerName": "Poseidon (Lord)",
     "seqId": 14,
     "wave": 25,
     "toLevel": 3
    },
    {
     "type": "Upgrade",
     "t": 271.0611,
     "preWave": false,
     "towerName": "Poseidon (Lord)",
     "seqId": 15,
     "wave": 25,
     "toLevel": 3
    },
    {
     "type": "Upgrade",
     "t": 288.4522,
     "preWave": false,
     "towerName": "Poseidon (Lord)",
     "seqId": 16,
     "wave": 26,
     "toLevel": 3
    },
    {
     "type": "Upgrade",
     "t": 289.066,
     "preWave": false,
     "towerName": "Galahad",
     "seqId": 7,
     "wave": 26,
     "toLevel": 3
    },
    {
     "type": "Upgrade",
     "t": 295.6657,
     "preWave": false,
     "towerName": "Galahad",
     "seqId": 8,
     "wave": 27,
     "toLevel": 3
    },
    {
     "type": "Upgrade",
     "t": 296.2739,
     "preWave": false,
     "towerName": "Galahad",
     "seqId": 9,
     "wave": 27,
     "toLevel": 3
    },
    {
     "type": "Upgrade",
     "t": 304.0483,
     "preWave": false,
     "towerName": "Galahad",
     "seqId": 10,
     "wave": 28,
     "toLevel": 3
    },
    {
     "type": "Upgrade",
     "t": 306.4701,
     "preWave": false,
     "towerName": "Poseidon (Lord)",
     "seqId": 14,
     "wave": 28,
     "toLevel": 4
    },
    {
     "type": "Upgrade",
     "t": 311.8167,
     "preWave": false,
     "towerName": "Dr. Omega",
     "seqId": 2,
     "wave": 29,
     "toLevel": 5
    },
    {
     "type": "Upgrade",
     "t": 317.5007,
     "preWave": false,
     "towerName": "Poseidon (Lord)",
     "seqId": 13,
     "wave": 30,
     "toLevel": 4
    },
    {
     "type": "Upgrade",
     "t": 333.4526,
     "preWave": false,
     "towerName": "Galahad",
     "seqId": 8,
     "wave": 31,
     "toLevel": 4
    },
    {
     "type": "Upgrade",
     "t": 334.0361,
     "preWave": false,
     "towerName": "Poseidon (Lord)",
     "seqId": 15,
     "wave": 31,
     "toLevel": 4
    },
    {
     "type": "Upgrade",
     "t": 339.7672,
     "preWave": false,
     "towerName": "Poseidon (Lord)",
     "seqId": 16,
     "wave": 32,
     "toLevel": 4
    },
    {
     "type": "Upgrade",
     "t": 350.8873,
     "preWave": false,
     "towerName": "Galahad",
     "seqId": 7,
     "wave": 33,
     "toLevel": 4
    },
    {
     "type": "Upgrade",
     "t": 359.8346,
     "preWave": false,
     "towerName": "Saint (Fallen)",
     "seqId": 11,
     "wave": 34,
     "toLevel": 4
    },
    {
     "type": "Upgrade",
     "t": 360.4426,
     "preWave": false,
     "towerName": "Saint (Fallen)",
     "seqId": 12,
     "wave": 34,
     "toLevel": 4
    },
    {
     "type": "Upgrade",
     "t": 371.2022,
     "preWave": false,
     "towerName": "Galahad",
     "seqId": 9,
     "wave": 35,
     "toLevel": 4
    },
    {
     "type": "Upgrade",
     "t": 379.8961,
     "preWave": false,
     "towerName": "Galahad",
     "seqId": 10,
     "wave": 36,
     "toLevel": 4
    },
    {
     "type": "Upgrade",
     "t": 389.7361,
     "preWave": false,
     "towerName": "Saint (Fallen)",
     "seqId": 11,
     "wave": 37,
     "toLevel": 5
    },
    {
     "type": "Upgrade",
     "t": 398.1954,
     "preWave": false,
     "towerName": "Saint (Fallen)",
     "seqId": 12,
     "wave": 38,
     "toLevel": 5
    },
    {
     "type": "Upgrade",
     "t": 398.7764,
     "preWave": false,
     "towerName": "Poseidon (Lord)",
     "seqId": 13,
     "wave": 38,
     "toLevel": 5
    },
    {
     "type": "Upgrade",
     "t": 407.4721,
     "preWave": false,
     "towerName": "Poseidon (Lord)",
     "seqId": 14,
     "wave": 39,
     "toLevel": 5
    },
    {
     "type": "Upgrade",
     "t": 417.9506,
     "preWave": false,
     "towerName": "Poseidon (Lord)",
     "seqId": 15,
     "wave": 40,
     "toLevel": 5
    },
    {
     "type": "Upgrade",
     "t": 0,
     "preWave": true,
     "towerName": "Poseidon (Lord)",
     "seqId": 16,
     "wave": 0,
     "toLevel": 5
    },
    {
     "type": "Upgrade",
     "t": 0,
     "preWave": true,
     "towerName": "Galahad",
     "seqId": 7,
     "wave": 0,
     "toLevel": 5
    },
    {
     "type": "Upgrade",
     "t": 0,
     "preWave": true,
     "towerName": "Galahad",
     "seqId": 9,
     "wave": 0,
     "toLevel": 5
    },
    {
     "type": "Upgrade",
     "t": 0,
     "preWave": true,
     "towerName": "Galahad",
     "seqId": 10,
     "wave": 0,
     "toLevel": 5
    },
    {
     "type": "Upgrade",
     "t": 0,
     "preWave": true,
     "towerName": "Poseidon (Lord)",
     "seqId": 14,
     "wave": 0,
     "toLevel": 6
    },
    {
     "type": "Upgrade",
     "t": 0,
     "preWave": true,
     "towerName": "Poseidon (Lord)",
     "seqId": 16,
     "wave": 0,
     "toLevel": 6
    },
    {
     "type": "Upgrade",
     "t": 0,
     "preWave": true,
     "towerName": "Poseidon (Lord)",
     "seqId": 15,
     "wave": 0,
     "toLevel": 6
    }
   ]
  }
 }
}

]==] },
	{ id = "C1E3Idle_P2", playerSlot = 2, usernamePrefix = "V", revision = 1, json = [==[
{
 "settings": {
  "asapPlayback": true,
  "autoSkills": true,
  "autoSkipWave": true,
  "skipDelay": 0.5,
  "autoSpeed": 2,
  "autoReady": true,
  "bossAutoSellEnabled": false,
  "selectedGameplay": "C1E3Idle_P2"
 },
 "gameplays": {
  "C1E3Idle_P2": {
   "map": "Chapter 1",
   "difficulty": "Expert",
   "waves": 40,
   "label": "C1E3Idle_P2",
   "baseTime": 434.6603,
   "recordedAt": 1797240128,
   "towers": {
    "Dr. Omega": 3,
    "Galahad": 4,
    "Orvann": 3,
    "Frost Princess": 3,
    "Dragon Slayer": 1
   },
   "steps": [
    {
     "type": "Place",
     "t": 0.0,
     "preWave": true,
     "towerName": "Dr. Omega",
     "seqId": 1,
     "x": -7.059226989746094,
     "y": -0.015,
     "z": 33.441749572753906,
     "wave": 0
    },
    {
     "type": "Place",
     "t": 19.1223,
     "preWave": false,
     "towerName": "Dr. Omega",
     "seqId": 2,
     "x": -12.059226989746094,
     "y": -0.015,
     "z": 30.441749572753906,
     "wave": 4
    },
    {
     "type": "Place",
     "t": 39.1351,
     "preWave": false,
     "towerName": "Dr. Omega",
     "seqId": 3,
     "x": -4.059226989746094,
     "y": -0.015,
     "z": 37.441749572753906,
     "wave": 6
    },
    {
     "type": "Place",
     "t": 50.8113,
     "preWave": false,
     "towerName": "Galahad",
     "seqId": 4,
     "x": -11.059226989746094,
     "y": -0.015,
     "z": 36.441749572753906,
     "wave": 7
    },
    {
     "type": "Place",
     "t": 51.6151,
     "preWave": false,
     "towerName": "Orvann",
     "seqId": 10,
     "x": -4.059226989746094,
     "y": -0.015,
     "z": -9.558250427246094,
     "wave": 7
    },
    {
     "type": "Place",
     "t": 60.8317,
     "preWave": false,
     "towerName": "Galahad",
     "seqId": 5,
     "x": 6.440773010253906,
     "y": -0.015,
     "z": 21.941749572753906,
     "wave": 8
    },
    {
     "type": "Place",
     "t": 69.6686,
     "preWave": false,
     "towerName": "Galahad",
     "seqId": 6,
     "x": -7.559226989746094,
     "y": -0.015,
     "z": 38.441749572753906,
     "wave": 9
    },
    {
     "type": "Upgrade",
     "t": 72.0809,
     "preWave": false,
     "towerName": "Orvann",
     "seqId": 10,
     "wave": 9,
     "toLevel": 1
    },
    {
     "type": "Place",
     "t": 78.8647,
     "preWave": false,
     "towerName": "Galahad",
     "seqId": 7,
     "x": -24.059226989746094,
     "y": -0.015,
     "z": 34.441749572753906,
     "wave": 10
    },
    {
     "type": "Upgrade",
     "t": 99.5495,
     "preWave": false,
     "towerName": "Dr. Omega",
     "seqId": 1,
     "wave": 11,
     "toLevel": 1
    },
    {
     "type": "Place",
     "t": 100.4238,
     "preWave": false,
     "towerName": "Orvann",
     "seqId": 8,
     "x": -0.05922698974609375,
     "y": -0.015,
     "z": 48.441749572753906,
     "wave": 11
    },
    {
     "type": "Place",
     "t": 101.5031,
     "preWave": false,
     "towerName": "Orvann",
     "seqId": 9,
     "x": 5.940773010253906,
     "y": -0.015,
     "z": 36.441749572753906,
     "wave": 11
    },
    {
     "type": "Upgrade",
     "t": 102.0446,
     "preWave": false,
     "towerName": "Orvann",
     "seqId": 8,
     "wave": 11,
     "toLevel": 1
    },
    {
     "type": "Upgrade",
     "t": 106.7976,
     "preWave": false,
     "towerName": "Orvann",
     "seqId": 9,
     "wave": 11,
     "toLevel": 1
    },
    {
     "type": "Upgrade",
     "t": 120.8467,
     "preWave": false,
     "towerName": "Orvann",
     "seqId": 8,
     "wave": 12,
     "toLevel": 2
    },
    {
     "type": "Upgrade",
     "t": 121.4996,
     "preWave": false,
     "towerName": "Orvann",
     "seqId": 9,
     "wave": 12,
     "toLevel": 2
    },
    {
     "type": "Upgrade",
     "t": 130.1664,
     "preWave": false,
     "towerName": "Orvann",
     "seqId": 8,
     "wave": 13,
     "toLevel": 3
    },
    {
     "type": "Upgrade",
     "t": 130.7177,
     "preWave": false,
     "towerName": "Orvann",
     "seqId": 10,
     "wave": 13,
     "toLevel": 2
    },
    {
     "type": "Upgrade",
     "t": 139.4507,
     "preWave": false,
     "towerName": "Orvann",
     "seqId": 9,
     "wave": 14,
     "toLevel": 3
    },
    {
     "type": "Upgrade",
     "t": 140.0788,
     "preWave": false,
     "towerName": "Orvann",
     "seqId": 10,
     "wave": 14,
     "toLevel": 3
    },
    {
     "type": "Upgrade",
     "t": 149.6476,
     "preWave": false,
     "towerName": "Orvann",
     "seqId": 8,
     "wave": 15,
     "toLevel": 4
    },
    {
     "type": "Upgrade",
     "t": 160.9977,
     "preWave": false,
     "towerName": "Orvann",
     "seqId": 9,
     "wave": 15,
     "toLevel": 4
    },
    {
     "type": "Upgrade",
     "t": 170.9391,
     "preWave": false,
     "towerName": "Orvann",
     "seqId": 10,
     "wave": 16,
     "toLevel": 4
    },
    {
     "type": "Upgrade",
     "t": 180.5231,
     "preWave": false,
     "towerName": "Orvann",
     "seqId": 8,
     "wave": 17,
     "toLevel": 5
    },
    {
     "type": "Upgrade",
     "t": 190.7696,
     "preWave": false,
     "towerName": "Orvann",
     "seqId": 9,
     "wave": 18,
     "toLevel": 5
    },
    {
     "type": "Upgrade",
     "t": 191.3445,
     "preWave": false,
     "towerName": "Orvann",
     "seqId": 10,
     "wave": 18,
     "toLevel": 5
    },
    {
     "type": "Upgrade",
     "t": 191.971,
     "preWave": false,
     "towerName": "Dr. Omega",
     "seqId": 2,
     "wave": 18,
     "toLevel": 1
    },
    {
     "type": "Upgrade",
     "t": 192.5965,
     "preWave": false,
     "towerName": "Dr. Omega",
     "seqId": 3,
     "wave": 18,
     "toLevel": 1
    },
    {
     "type": "Place",
     "t": 204.2262,
     "preWave": false,
     "towerName": "Frost Princess",
     "seqId": 11,
     "x": -3.0592269897460938,
     "y": -0.015,
     "z": 16.441749572753906,
     "wave": 19
    },
    {
     "type": "Upgrade",
     "t": 204.8154,
     "preWave": false,
     "towerName": "Frost Princess",
     "seqId": 11,
     "wave": 19,
     "toLevel": 1
    },
    {
     "type": "Place",
     "t": 205.8788,
     "preWave": false,
     "towerName": "Frost Princess",
     "seqId": 12,
     "x": 7.940773010253906,
     "y": -0.015,
     "z": 6.441749572753906,
     "wave": 19
    },
    {
     "type": "Upgrade",
     "t": 206.4308,
     "preWave": false,
     "towerName": "Frost Princess",
     "seqId": 12,
     "wave": 19,
     "toLevel": 1
    },
    {
     "type": "Place",
     "t": 207.3196,
     "preWave": false,
     "towerName": "Frost Princess",
     "seqId": 13,
     "x": 2.9407730102539062,
     "y": -0.015,
     "z": 3.4417495727539062,
     "wave": 19
    },
    {
     "type": "Upgrade",
     "t": 207.8706,
     "preWave": false,
     "towerName": "Frost Princess",
     "seqId": 13,
     "wave": 19,
     "toLevel": 1
    },
    {
     "type": "Upgrade",
     "t": 208.4728,
     "preWave": false,
     "towerName": "Dr. Omega",
     "seqId": 1,
     "wave": 19,
     "toLevel": 2
    },
    {
     "type": "Upgrade",
     "t": 209.0233,
     "preWave": false,
     "towerName": "Dr. Omega",
     "seqId": 2,
     "wave": 19,
     "toLevel": 2
    },
    {
     "type": "Upgrade",
     "t": 212.6314,
     "preWave": false,
     "towerName": "Dr. Omega",
     "seqId": 3,
     "wave": 20,
     "toLevel": 2
    },
    {
     "type": "Upgrade",
     "t": 213.2184,
     "preWave": false,
     "towerName": "Galahad",
     "seqId": 4,
     "wave": 20,
     "toLevel": 1
    },
    {
     "type": "Upgrade",
     "t": 213.8248,
     "preWave": false,
     "towerName": "Galahad",
     "seqId": 5,
     "wave": 20,
     "toLevel": 1
    },
    {
     "type": "Upgrade",
     "t": 214.4688,
     "preWave": false,
     "towerName": "Galahad",
     "seqId": 6,
     "wave": 20,
     "toLevel": 1
    },
    {
     "type": "Upgrade",
     "t": 215.0941,
     "preWave": false,
     "towerName": "Galahad",
     "seqId": 7,
     "wave": 20,
     "toLevel": 1
    },
    {
     "type": "Upgrade",
     "t": 215.7163,
     "preWave": false,
     "towerName": "Frost Princess",
     "seqId": 11,
     "wave": 20,
     "toLevel": 2
    },
    {
     "type": "Upgrade",
     "t": 234.0062,
     "preWave": false,
     "towerName": "Frost Princess",
     "seqId": 12,
     "wave": 21,
     "toLevel": 2
    },
    {
     "type": "Upgrade",
     "t": 234.6656,
     "preWave": false,
     "towerName": "Frost Princess",
     "seqId": 13,
     "wave": 21,
     "toLevel": 2
    },
    {
     "type": "Place",
     "t": 235.4173,
     "preWave": false,
     "towerName": "Dragon Slayer",
     "seqId": 14,
     "x": -3.0592269897460938,
     "y": -0.015,
     "z": 43.441749572753906,
     "wave": 21
    },
    {
     "type": "Upgrade",
     "t": 236.0017,
     "preWave": false,
     "towerName": "Dragon Slayer",
     "seqId": 14,
     "wave": 21,
     "toLevel": 1
    },
    {
     "type": "Upgrade",
     "t": 238.6533,
     "preWave": false,
     "towerName": "Dr. Omega",
     "seqId": 1,
     "wave": 21,
     "toLevel": 3
    },
    {
     "type": "Upgrade",
     "t": 243.4534,
     "preWave": false,
     "towerName": "Dr. Omega",
     "seqId": 2,
     "wave": 22,
     "toLevel": 3
    },
    {
     "type": "Upgrade",
     "t": 244.0655,
     "preWave": false,
     "towerName": "Dr. Omega",
     "seqId": 3,
     "wave": 22,
     "toLevel": 3
    },
    {
     "type": "Upgrade",
     "t": 244.6857,
     "preWave": false,
     "towerName": "Frost Princess",
     "seqId": 11,
     "wave": 22,
     "toLevel": 3
    },
    {
     "type": "Upgrade",
     "t": 253.3581,
     "preWave": false,
     "towerName": "Frost Princess",
     "seqId": 12,
     "wave": 23,
     "toLevel": 3
    },
    {
     "type": "Upgrade",
     "t": 253.9002,
     "preWave": false,
     "towerName": "Frost Princess",
     "seqId": 13,
     "wave": 23,
     "toLevel": 3
    },
    {
     "type": "Upgrade",
     "t": 254.4656,
     "preWave": false,
     "towerName": "Frost Princess",
     "seqId": 13,
     "wave": 23,
     "toLevel": 4
    },
    {
     "type": "Upgrade",
     "t": 263.2032,
     "preWave": false,
     "towerName": "Galahad",
     "seqId": 4,
     "wave": 24,
     "toLevel": 2
    },
    {
     "type": "Upgrade",
     "t": 263.8428,
     "preWave": false,
     "towerName": "Galahad",
     "seqId": 5,
     "wave": 24,
     "toLevel": 2
    },
    {
     "type": "Upgrade",
     "t": 264.4547,
     "preWave": false,
     "towerName": "Galahad",
     "seqId": 6,
     "wave": 24,
     "toLevel": 2
    },
    {
     "type": "Upgrade",
     "t": 270.3995,
     "preWave": false,
     "towerName": "Galahad",
     "seqId": 7,
     "wave": 25,
     "toLevel": 2
    },
    {
     "type": "Upgrade",
     "t": 271.0185,
     "preWave": false,
     "towerName": "Dr. Omega",
     "seqId": 2,
     "wave": 25,
     "toLevel": 4
    },
    {
     "type": "Upgrade",
     "t": 288.454,
     "preWave": false,
     "towerName": "Dr. Omega",
     "seqId": 3,
     "wave": 26,
     "toLevel": 4
    },
    {
     "type": "Upgrade",
     "t": 289.0521,
     "preWave": false,
     "towerName": "Dragon Slayer",
     "seqId": 14,
     "wave": 26,
     "toLevel": 2
    },
    {
     "type": "Upgrade",
     "t": 295.7114,
     "preWave": false,
     "towerName": "Frost Princess",
     "seqId": 11,
     "wave": 27,
     "toLevel": 4
    },
    {
     "type": "Upgrade",
     "t": 296.2589,
     "preWave": false,
     "towerName": "Frost Princess",
     "seqId": 12,
     "wave": 27,
     "toLevel": 4
    },
    {
     "type": "Upgrade",
     "t": 304.4146,
     "preWave": false,
     "towerName": "Galahad",
     "seqId": 4,
     "wave": 28,
     "toLevel": 3
    },
    {
     "type": "Upgrade",
     "t": 305.0199,
     "preWave": false,
     "towerName": "Galahad",
     "seqId": 5,
     "wave": 28,
     "toLevel": 3
    },
    {
     "type": "Upgrade",
     "t": 311.8635,
     "preWave": false,
     "towerName": "Galahad",
     "seqId": 6,
     "wave": 29,
     "toLevel": 3
    },
    {
     "type": "Upgrade",
     "t": 312.4256,
     "preWave": false,
     "towerName": "Galahad",
     "seqId": 7,
     "wave": 29,
     "toLevel": 3
    },
    {
     "type": "Upgrade",
     "t": 317.5198,
     "preWave": false,
     "towerName": "Dragon Slayer",
     "seqId": 14,
     "wave": 30,
     "toLevel": 3
    },
    {
     "type": "Upgrade",
     "t": 318.0988,
     "preWave": false,
     "towerName": "Dr. Omega",
     "seqId": 2,
     "wave": 30,
     "toLevel": 5
    },
    {
     "type": "Upgrade",
     "t": 333.3778,
     "preWave": false,
     "towerName": "Dr. Omega",
     "seqId": 3,
     "wave": 31,
     "toLevel": 5
    },
    {
     "type": "Upgrade",
     "t": 339.6646,
     "preWave": false,
     "towerName": "Galahad",
     "seqId": 4,
     "wave": 32,
     "toLevel": 4
    },
    {
     "type": "Upgrade",
     "towerName": "Galahad",
     "seqId": 4,
     "toLevel": 5,
     "t": 350.7373,
     "wave": 33,
     "preWave": false
    },
    {
     "type": "Upgrade",
     "t": 359.7911,
     "preWave": false,
     "towerName": "Galahad",
     "seqId": 6,
     "wave": 34,
     "toLevel": 4
    },
    {
     "type": "Upgrade",
     "t": 371.2395,
     "preWave": false,
     "towerName": "Galahad",
     "seqId": 7,
     "wave": 35,
     "toLevel": 4
    },
    {
     "type": "Upgrade",
     "t": 379.9369,
     "preWave": false,
     "towerName": "Frost Princess",
     "seqId": 11,
     "wave": 36,
     "toLevel": 5
    },
    {
     "type": "Upgrade",
     "t": 389.7958,
     "preWave": false,
     "towerName": "Frost Princess",
     "seqId": 12,
     "wave": 37,
     "toLevel": 5
    },
    {
     "type": "Upgrade",
     "t": 390.3469,
     "preWave": false,
     "towerName": "Frost Princess",
     "seqId": 13,
     "wave": 37,
     "toLevel": 5
    },
    {
     "type": "Upgrade",
     "t": 404.505,
     "preWave": false,
     "towerName": "Galahad",
     "seqId": 6,
     "wave": 38,
     "toLevel": 5
    },
    {
     "type": "Upgrade",
     "t": 416.842,
     "preWave": false,
     "towerName": "Galahad",
     "seqId": 7,
     "wave": 39,
     "toLevel": 5
    },
    {
     "type": "Upgrade",
     "t": 427.589,
     "preWave": false,
     "towerName": "Dragon Slayer",
     "seqId": 14,
     "wave": 40,
     "toLevel": 4
    },
    {
     "type": "Upgrade",
     "t": 0,
     "preWave": true,
     "towerName": "Frost Princess",
     "seqId": 11,
     "wave": 0,
     "toLevel": 6
    },
    {
     "type": "Upgrade",
     "t": 0,
     "preWave": true,
     "towerName": "Frost Princess",
     "seqId": 12,
     "wave": 0,
     "toLevel": 6
    },
    {
     "type": "Upgrade",
     "t": 0,
     "preWave": true,
     "towerName": "Frost Princess",
     "seqId": 13,
     "wave": 0,
     "toLevel": 6
    },
    {
     "type": "Upgrade",
     "t": 0,
     "preWave": true,
     "towerName": "Dragon Slayer",
     "seqId": 14,
     "wave": 0,
     "toLevel": 5
    },
    {
     "type": "Upgrade",
     "t": 0,
     "preWave": true,
     "towerName": "Dragon Slayer",
     "seqId": 14,
     "wave": 0,
     "toLevel": 6
    },
    {
     "type": "Upgrade",
     "t": 0,
     "preWave": true,
     "towerName": "Dragon Slayer",
     "seqId": 14,
     "wave": 0,
     "toLevel": 7
    }
   ]
  }
 }
}

]==] },
	{ id = "NorthSpeed3_P1", playerSlot = 1, usernamePrefix = "I", revision = 1, json = [==[
{
 "settings": {
  "asapPlayback": true,
  "autoSkills": true,
  "autoSkipWave": true,
  "skipDelay": 0.1,
  "autoSpeed": 2,
  "autoReady": true,
  "bossAutoSellEnabled": false,
  "selectedGameplay": "NorthSpeed3_P1"
 },
 "gameplays": {
  "NorthSpeed3_P1": {
   "map": "2026 Christmas 1",
   "difficulty": "Hard",
   "waves": 35,
   "label": "NorthSpeed3_P1",
   "baseTime": 691.5,
   "recordedAt": 1797264456,
   "towers": {
    "Dr. Omega": 3,
    "Orvann": 3,
    "Galahad": 4,
    "Poseidon (Lord)": 4,
    "Saint (Fallen)": 2
   },
   "steps": [
    {
     "type": "Place",
     "towerName": "Dr. Omega",
     "seqId": 1,
     "x": -1.789154052734375,
     "y": -1.14,
     "z": -45.978240966796875,
     "t": 0.0,
     "wave": 0,
     "preWave": true
    },
    {
     "type": "Place",
     "towerName": "Orvann",
     "seqId": 2,
     "x": 8.210845947265625,
     "y": -1.14,
     "z": -30.978240966796875,
     "t": 13.2,
     "wave": 2,
     "preWave": false
    },
    {
     "type": "Place",
     "towerName": "Orvann",
     "seqId": 3,
     "x": 15.210845947265625,
     "y": -1.14,
     "z": -30.978240966796875,
     "t": 14.5,
     "wave": 3,
     "preWave": false
    },
    {
     "type": "Place",
     "towerName": "Dr. Omega",
     "seqId": 4,
     "x": 1.710845947265625,
     "y": -1.14,
     "z": -44.978240966796875,
     "t": 20.6,
     "wave": 4,
     "preWave": false
    },
    {
     "type": "Place",
     "towerName": "Galahad",
     "seqId": 5,
     "x": -6.789154052734375,
     "y": -1.14,
     "z": -56.978240966796875,
     "t": 32.7,
     "wave": 6,
     "preWave": false
    },
    {
     "type": "Upgrade",
     "towerName": "Dr. Omega",
     "seqId": 1,
     "toLevel": 1,
     "t": 38.4,
     "wave": 7,
     "preWave": false
    },
    {
     "type": "Place",
     "towerName": "Orvann",
     "seqId": 6,
     "x": 12.210845947265625,
     "y": -1.14,
     "z": -31.978240966796875,
     "t": 39.4,
     "wave": 7,
     "preWave": false
    },
    {
     "type": "Upgrade",
     "towerName": "Galahad",
     "seqId": 5,
     "toLevel": 1,
     "t": 51.7,
     "wave": 8,
     "preWave": false
    },
    {
     "type": "Place",
     "towerName": "Poseidon (Lord)",
     "seqId": 7,
     "x": 5.210845947265625,
     "y": -1.14,
     "z": -43.478240966796875,
     "t": 65.9,
     "wave": 9,
     "preWave": false
    },
    {
     "type": "Upgrade",
     "towerName": "Poseidon (Lord)",
     "seqId": 7,
     "toLevel": 1,
     "t": 82.7,
     "wave": 10,
     "preWave": false
    },
    {
     "type": "Upgrade",
     "towerName": "Poseidon (Lord)",
     "seqId": 7,
     "toLevel": 2,
     "t": 102.8,
     "wave": 12,
     "preWave": false
    },
    {
     "type": "Place",
     "towerName": "Galahad",
     "seqId": 8,
     "x": -1.289154052734375,
     "y": -1.14,
     "z": -65.47824096679688,
     "t": 109.2,
     "wave": 12,
     "preWave": false
    },
    {
     "type": "Upgrade",
     "towerName": "Orvann",
     "seqId": 6,
     "toLevel": 1,
     "t": 112.2,
     "wave": 12,
     "preWave": false
    },
    {
     "type": "Upgrade",
     "towerName": "Orvann",
     "seqId": 2,
     "toLevel": 1,
     "t": 116.4,
     "wave": 12,
     "preWave": false
    },
    {
     "type": "Upgrade",
     "towerName": "Orvann",
     "seqId": 3,
     "toLevel": 1,
     "t": 121.5,
     "wave": 12,
     "preWave": false
    },
    {
     "type": "Upgrade",
     "towerName": "Orvann",
     "seqId": 6,
     "toLevel": 2,
     "t": 122.7,
     "wave": 13,
     "preWave": false
    },
    {
     "type": "Upgrade",
     "towerName": "Orvann",
     "seqId": 2,
     "toLevel": 2,
     "t": 123.3,
     "wave": 13,
     "preWave": false
    },
    {
     "type": "Upgrade",
     "towerName": "Orvann",
     "seqId": 3,
     "toLevel": 2,
     "t": 127.2,
     "wave": 13,
     "preWave": false
    },
    {
     "type": "Upgrade",
     "towerName": "Orvann",
     "seqId": 6,
     "toLevel": 3,
     "t": 141.9,
     "wave": 14,
     "preWave": false
    },
    {
     "type": "Upgrade",
     "towerName": "Orvann",
     "seqId": 2,
     "toLevel": 3,
     "t": 142.5,
     "wave": 14,
     "preWave": false
    },
    {
     "type": "Upgrade",
     "towerName": "Orvann",
     "seqId": 3,
     "toLevel": 3,
     "t": 152.4,
     "wave": 14,
     "preWave": false
    },
    {
     "type": "Upgrade",
     "towerName": "Orvann",
     "seqId": 6,
     "toLevel": 4,
     "t": 162.9,
     "wave": 15,
     "preWave": false
    },
    {
     "type": "Upgrade",
     "towerName": "Orvann",
     "seqId": 2,
     "toLevel": 4,
     "t": 165.0,
     "wave": 15,
     "preWave": false
    },
    {
     "type": "Upgrade",
     "towerName": "Orvann",
     "seqId": 3,
     "toLevel": 4,
     "t": 182.4,
     "wave": 16,
     "preWave": false
    },
    {
     "type": "Upgrade",
     "towerName": "Orvann",
     "seqId": 6,
     "toLevel": 5,
     "t": 190.8,
     "wave": 16,
     "preWave": false
    },
    {
     "type": "Upgrade",
     "towerName": "Orvann",
     "seqId": 2,
     "toLevel": 5,
     "t": 203.4,
     "wave": 17,
     "preWave": false
    },
    {
     "type": "Upgrade",
     "towerName": "Orvann",
     "seqId": 3,
     "toLevel": 5,
     "t": 207.3,
     "wave": 17,
     "preWave": false
    },
    {
     "type": "Upgrade",
     "towerName": "Dr. Omega",
     "seqId": 1,
     "toLevel": 2,
     "t": 211.8,
     "wave": 17,
     "preWave": false
    },
    {
     "type": "Upgrade",
     "towerName": "Poseidon (Lord)",
     "seqId": 7,
     "toLevel": 3,
     "t": 224.1,
     "wave": 18,
     "preWave": false
    },
    {
     "type": "Upgrade",
     "towerName": "Poseidon (Lord)",
     "seqId": 7,
     "toLevel": 4,
     "t": 234.3,
     "wave": 18,
     "preWave": false
    },
    {
     "type": "Upgrade",
     "towerName": "Galahad",
     "seqId": 5,
     "toLevel": 2,
     "t": 241.5,
     "wave": 19,
     "preWave": false
    },
    {
     "type": "Upgrade",
     "towerName": "Galahad",
     "seqId": 5,
     "toLevel": 3,
     "t": 242.1,
     "wave": 19,
     "preWave": false
    },
    {
     "type": "Upgrade",
     "towerName": "Galahad",
     "seqId": 5,
     "toLevel": 4,
     "t": 262.5,
     "wave": 20,
     "preWave": false
    },
    {
     "type": "Upgrade",
     "towerName": "Galahad",
     "seqId": 5,
     "toLevel": 5,
     "t": 283.2,
     "wave": 21,
     "preWave": false
    },
    {
     "type": "Upgrade",
     "towerName": "Poseidon (Lord)",
     "seqId": 7,
     "toLevel": 5,
     "t": 293.4,
     "wave": 21,
     "preWave": false
    },
    {
     "type": "Upgrade",
     "towerName": "Poseidon (Lord)",
     "seqId": 7,
     "toLevel": 6,
     "t": 317.1,
     "wave": 22,
     "preWave": false
    },
    {
     "type": "Upgrade",
     "towerName": "Dr. Omega",
     "seqId": 1,
     "toLevel": 3,
     "t": 325.2,
     "wave": 23,
     "preWave": false
    },
    {
     "type": "Upgrade",
     "towerName": "Dr. Omega",
     "seqId": 1,
     "toLevel": 4,
     "t": 325.8,
     "wave": 23,
     "preWave": false
    },
    {
     "type": "Upgrade",
     "towerName": "Dr. Omega",
     "seqId": 1,
     "toLevel": 5,
     "t": 333.6,
     "wave": 23,
     "preWave": false
    },
    {
     "type": "Upgrade",
     "towerName": "Dr. Omega",
     "seqId": 4,
     "toLevel": 1,
     "t": 334.2,
     "wave": 23,
     "preWave": false
    },
    {
     "type": "Upgrade",
     "towerName": "Dr. Omega",
     "seqId": 4,
     "toLevel": 2,
     "t": 338.4,
     "wave": 23,
     "preWave": false
    },
    {
     "type": "Place",
     "towerName": "Saint (Fallen)",
     "seqId": 9,
     "x": 7.710845947265625,
     "y": -1.14,
     "z": -47.978240966796875,
     "t": 341.5,
     "wave": 23,
     "preWave": false
    },
    {
     "type": "Upgrade",
     "towerName": "Saint (Fallen)",
     "seqId": 9,
     "toLevel": 1,
     "t": 343.0,
     "wave": 23,
     "preWave": false
    },
    {
     "type": "Upgrade",
     "towerName": "Saint (Fallen)",
     "seqId": 9,
     "toLevel": 2,
     "t": 346.0,
     "wave": 24,
     "preWave": false
    },
    {
     "type": "Upgrade",
     "towerName": "Saint (Fallen)",
     "seqId": 9,
     "toLevel": 3,
     "t": 346.6,
     "wave": 24,
     "preWave": false
    },
    {
     "type": "Upgrade",
     "towerName": "Saint (Fallen)",
     "seqId": 9,
     "toLevel": 4,
     "t": 357.1,
     "wave": 24,
     "preWave": false
    },
    {
     "type": "Upgrade",
     "towerName": "Saint (Fallen)",
     "seqId": 9,
     "toLevel": 5,
     "t": 367.0,
     "wave": 25,
     "preWave": false
    },
    {
     "type": "Upgrade",
     "towerName": "Galahad",
     "seqId": 8,
     "toLevel": 1,
     "t": 367.6,
     "wave": 25,
     "preWave": false
    },
    {
     "type": "Upgrade",
     "towerName": "Galahad",
     "seqId": 8,
     "toLevel": 2,
     "t": 368.2,
     "wave": 25,
     "preWave": false
    },
    {
     "type": "Upgrade",
     "towerName": "Galahad",
     "seqId": 8,
     "toLevel": 3,
     "t": 377.8,
     "wave": 25,
     "preWave": false
    },
    {
     "type": "Upgrade",
     "towerName": "Galahad",
     "seqId": 8,
     "toLevel": 4,
     "t": 387.7,
     "wave": 26,
     "preWave": false
    },
    {
     "type": "Upgrade",
     "towerName": "Galahad",
     "seqId": 8,
     "toLevel": 5,
     "t": 401.2,
     "wave": 26,
     "preWave": false
    },
    {
     "type": "Place",
     "towerName": "Galahad",
     "seqId": 10,
     "x": -9.789154052734375,
     "y": -1.14,
     "z": -55.978240966796875,
     "t": 402.2,
     "wave": 26,
     "preWave": false
    },
    {
     "type": "Upgrade",
     "towerName": "Galahad",
     "seqId": 10,
     "toLevel": 1,
     "t": 404.6,
     "wave": 26,
     "preWave": false
    },
    {
     "type": "Upgrade",
     "towerName": "Galahad",
     "seqId": 10,
     "toLevel": 2,
     "t": 406.7,
     "wave": 26,
     "preWave": false
    },
    {
     "type": "Upgrade",
     "towerName": "Galahad",
     "seqId": 10,
     "toLevel": 3,
     "t": 408.8,
     "wave": 27,
     "preWave": false
    },
    {
     "type": "Upgrade",
     "towerName": "Galahad",
     "seqId": 10,
     "toLevel": 4,
     "t": 418.1,
     "wave": 27,
     "preWave": false
    },
    {
     "type": "Upgrade",
     "towerName": "Galahad",
     "seqId": 10,
     "toLevel": 5,
     "t": 429.5,
     "wave": 28,
     "preWave": false
    },
    {
     "type": "Place",
     "towerName": "Galahad",
     "seqId": 11,
     "x": 14.710845947265625,
     "y": -1.14,
     "z": -59.978240966796875,
     "t": 430.5,
     "wave": 28,
     "preWave": false
    },
    {
     "type": "Upgrade",
     "towerName": "Galahad",
     "seqId": 11,
     "toLevel": 1,
     "t": 431.1,
     "wave": 28,
     "preWave": false
    },
    {
     "type": "Upgrade",
     "towerName": "Galahad",
     "seqId": 11,
     "toLevel": 2,
     "t": 431.7,
     "wave": 28,
     "preWave": false
    },
    {
     "type": "Upgrade",
     "towerName": "Galahad",
     "seqId": 11,
     "toLevel": 3,
     "t": 436.5,
     "wave": 28,
     "preWave": false
    },
    {
     "type": "Upgrade",
     "towerName": "Galahad",
     "seqId": 11,
     "toLevel": 4,
     "t": 446.7,
     "wave": 28,
     "preWave": false
    },
    {
     "type": "Upgrade",
     "towerName": "Galahad",
     "seqId": 11,
     "toLevel": 5,
     "t": 451.2,
     "wave": 29,
     "preWave": false
    },
    {
     "type": "Place",
     "towerName": "Poseidon (Lord)",
     "seqId": 12,
     "x": -13.789154052734375,
     "y": -1.14,
     "z": -48.978240966796875,
     "t": 454.0,
     "wave": 29,
     "preWave": false
    },
    {
     "type": "Upgrade",
     "towerName": "Poseidon (Lord)",
     "seqId": 12,
     "toLevel": 1,
     "t": 455.8,
     "wave": 29,
     "preWave": false
    },
    {
     "type": "Upgrade",
     "towerName": "Poseidon (Lord)",
     "seqId": 12,
     "toLevel": 2,
     "t": 456.4,
     "wave": 29,
     "preWave": false
    },
    {
     "type": "Upgrade",
     "towerName": "Poseidon (Lord)",
     "seqId": 12,
     "toLevel": 3,
     "t": 462.7,
     "wave": 29,
     "preWave": false
    },
    {
     "type": "Upgrade",
     "towerName": "Poseidon (Lord)",
     "seqId": 12,
     "toLevel": 4,
     "t": 467.8,
     "wave": 29,
     "preWave": false
    },
    {
     "type": "Upgrade",
     "towerName": "Poseidon (Lord)",
     "seqId": 12,
     "toLevel": 5,
     "t": 471.4,
     "wave": 30,
     "preWave": false
    },
    {
     "type": "Upgrade",
     "towerName": "Poseidon (Lord)",
     "seqId": 12,
     "toLevel": 6,
     "t": 483.7,
     "wave": 30,
     "preWave": false
    },
    {
     "type": "Place",
     "towerName": "Poseidon (Lord)",
     "seqId": 13,
     "x": 11.210845947265625,
     "y": -1.14,
     "z": -47.978240966796875,
     "t": 488.0,
     "wave": 30,
     "preWave": false
    },
    {
     "type": "Upgrade",
     "towerName": "Poseidon (Lord)",
     "seqId": 13,
     "toLevel": 1,
     "t": 488.6,
     "wave": 30,
     "preWave": false
    },
    {
     "type": "Upgrade",
     "towerName": "Poseidon (Lord)",
     "seqId": 13,
     "toLevel": 2,
     "t": 489.2,
     "wave": 30,
     "preWave": false
    },
    {
     "type": "Upgrade",
     "towerName": "Poseidon (Lord)",
     "seqId": 13,
     "toLevel": 3,
     "t": 492.2,
     "wave": 31,
     "preWave": false
    },
    {
     "type": "Upgrade",
     "towerName": "Poseidon (Lord)",
     "seqId": 13,
     "toLevel": 4,
     "t": 492.8,
     "wave": 31,
     "preWave": false
    },
    {
     "type": "Upgrade",
     "towerName": "Poseidon (Lord)",
     "seqId": 13,
     "toLevel": 5,
     "t": 499.4,
     "wave": 31,
     "preWave": false
    },
    {
     "type": "Upgrade",
     "towerName": "Poseidon (Lord)",
     "seqId": 13,
     "toLevel": 6,
     "t": 513.2,
     "wave": 32,
     "preWave": false
    },
    {
     "type": "Place",
     "towerName": "Dr. Omega",
     "seqId": 14,
     "x": 7.710845947265625,
     "y": -1.14,
     "z": -59.478240966796875,
     "t": 514.2,
     "wave": 32,
     "preWave": false
    },
    {
     "type": "Upgrade",
     "towerName": "Dr. Omega",
     "seqId": 14,
     "toLevel": 1,
     "t": 514.8,
     "wave": 32,
     "preWave": false
    },
    {
     "type": "Upgrade",
     "towerName": "Dr. Omega",
     "seqId": 14,
     "toLevel": 2,
     "t": 515.4,
     "wave": 32,
     "preWave": false
    },
    {
     "type": "Upgrade",
     "towerName": "Dr. Omega",
     "seqId": 14,
     "toLevel": 3,
     "t": 516.0,
     "wave": 32,
     "preWave": false
    },
    {
     "type": "Upgrade",
     "towerName": "Dr. Omega",
     "seqId": 14,
     "toLevel": 4,
     "t": 519.0,
     "wave": 32,
     "preWave": false
    },
    {
     "type": "Upgrade",
     "towerName": "Dr. Omega",
     "seqId": 14,
     "toLevel": 5,
     "t": 522.3,
     "wave": 32,
     "preWave": false
    },
    {
     "type": "Place",
     "towerName": "Poseidon (Lord)",
     "seqId": 15,
     "x": -9.789154052734375,
     "y": -1.14,
     "z": -63.478240966796875,
     "t": 523.3,
     "wave": 32,
     "preWave": false
    },
    {
     "type": "Upgrade",
     "towerName": "Poseidon (Lord)",
     "seqId": 15,
     "toLevel": 1,
     "t": 526.9,
     "wave": 32,
     "preWave": false
    },
    {
     "type": "Upgrade",
     "towerName": "Poseidon (Lord)",
     "seqId": 15,
     "toLevel": 2,
     "t": 527.5,
     "wave": 32,
     "preWave": false
    },
    {
     "type": "Upgrade",
     "towerName": "Poseidon (Lord)",
     "seqId": 15,
     "toLevel": 3,
     "t": 530.8,
     "wave": 32,
     "preWave": false
    },
    {
     "type": "Upgrade",
     "towerName": "Poseidon (Lord)",
     "seqId": 15,
     "toLevel": 4,
     "t": 534.1,
     "wave": 33,
     "preWave": false
    },
    {
     "type": "Upgrade",
     "towerName": "Poseidon (Lord)",
     "seqId": 15,
     "toLevel": 5,
     "t": 534.7,
     "wave": 33,
     "preWave": false
    },
    {
     "type": "Upgrade",
     "towerName": "Poseidon (Lord)",
     "seqId": 15,
     "toLevel": 6,
     "t": 541.9,
     "wave": 33,
     "preWave": false
    },
    {
     "type": "Upgrade",
     "towerName": "Dr. Omega",
     "seqId": 4,
     "toLevel": 3,
     "t": 543.4,
     "wave": 33,
     "preWave": false
    },
    {
     "type": "Upgrade",
     "towerName": "Dr. Omega",
     "seqId": 4,
     "toLevel": 4,
     "t": 546.4,
     "wave": 33,
     "preWave": false
    },
    {
     "type": "Upgrade",
     "towerName": "Dr. Omega",
     "seqId": 4,
     "toLevel": 5,
     "t": 547.0,
     "wave": 33,
     "preWave": false
    },
    {
     "type": "Place",
     "towerName": "Saint (Fallen)",
     "seqId": 16,
     "x": 4.210845947265625,
     "y": -1.14,
     "z": -47.978240966796875,
     "t": 548.6,
     "wave": 33,
     "preWave": false
    },
    {
     "type": "Upgrade",
     "towerName": "Saint (Fallen)",
     "seqId": 16,
     "toLevel": 1,
     "t": 551.6,
     "wave": 33,
     "preWave": false
    },
    {
     "type": "Upgrade",
     "towerName": "Saint (Fallen)",
     "seqId": 16,
     "toLevel": 2,
     "t": 554.0,
     "wave": 33,
     "preWave": false
    },
    {
     "type": "Upgrade",
     "towerName": "Saint (Fallen)",
     "seqId": 16,
     "toLevel": 3,
     "t": 554.6,
     "wave": 34,
     "preWave": false
    },
    {
     "type": "Upgrade",
     "towerName": "Saint (Fallen)",
     "seqId": 16,
     "toLevel": 4,
     "t": 555.2,
     "wave": 34,
     "preWave": false
    },
    {
     "type": "Upgrade",
     "towerName": "Saint (Fallen)",
     "seqId": 16,
     "toLevel": 5,
     "t": 559.7,
     "wave": 34,
     "preWave": false
    }
   ]
  }
 }
}

]==] },
	{ id = "NorthSpeed3_P2", playerSlot = 2, usernamePrefix = "V", revision = 1, json = [==[
{
 "settings": {
  "asapPlayback": true,
  "autoSkills": true,
  "autoSkipWave": true,
  "skipDelay": 0.1,
  "autoSpeed": 2,
  "autoReady": true,
  "bossAutoSellEnabled": false,
  "selectedGameplay": "NorthSpeed3_P2"
 },
 "gameplays": {
  "NorthSpeed3_P2": {
   "map": "2026 Christmas 1",
   "difficulty": "Hard",
   "waves": 35,
   "label": "NorthSpeed3_P2",
   "baseTime": 691.5,
   "recordedAt": 1797264456,
   "towers": {
    "Dr. Omega": 3,
    "Orvann": 3,
    "Rose & Iron": 2,
    "Dragon Slayer": 1,
    "Frost Princess": 3
   },
   "steps": [
    {
     "type": "Place",
     "towerName": "Dr. Omega",
     "seqId": 1,
     "x": 0.710845947265625,
     "y": -1.14,
     "z": -47.978240966796875,
     "t": 0.0,
     "wave": 0,
     "preWave": true
    },
    {
     "type": "Place",
     "towerName": "Orvann",
     "seqId": 2,
     "x": 15.210845947265625,
     "y": -1.14,
     "z": -34.978240966796875,
     "t": 13.2,
     "wave": 2,
     "preWave": false
    },
    {
     "type": "Place",
     "towerName": "Orvann",
     "seqId": 3,
     "x": -2.789154052734375,
     "y": -1.14,
     "z": -35.978240966796875,
     "t": 14.5,
     "wave": 3,
     "preWave": false
    },
    {
     "type": "Upgrade",
     "towerName": "Dr. Omega",
     "seqId": 1,
     "toLevel": 1,
     "t": 25.9,
     "wave": 5,
     "preWave": false
    },
    {
     "type": "Place",
     "towerName": "Dr. Omega",
     "seqId": 4,
     "x": 3.210845947265625,
     "y": -1.14,
     "z": -50.978240966796875,
     "t": 33.2,
     "wave": 6,
     "preWave": false
    },
    {
     "type": "Place",
     "towerName": "Rose & Iron",
     "seqId": 5,
     "x": -7.789154052734375,
     "y": -1.14,
     "z": -53.478240966796875,
     "t": 39.0,
     "wave": 7,
     "preWave": false
    },
    {
     "type": "Place",
     "towerName": "Orvann",
     "seqId": 6,
     "x": 11.210845947265625,
     "y": -1.14,
     "z": -34.978240966796875,
     "t": 40.0,
     "wave": 7,
     "preWave": false
    },
    {
     "type": "Upgrade",
     "towerName": "Rose & Iron",
     "seqId": 5,
     "toLevel": 1,
     "t": 46.9,
     "wave": 8,
     "preWave": false
    },
    {
     "type": "Place",
     "towerName": "Dragon Slayer",
     "seqId": 7,
     "x": 5.210845947265625,
     "y": -1.14,
     "z": -53.978240966796875,
     "t": 72.2,
     "wave": 10,
     "preWave": false
    },
    {
     "type": "Upgrade",
     "towerName": "Dragon Slayer",
     "seqId": 7,
     "toLevel": 1,
     "t": 87.8,
     "wave": 11,
     "preWave": false
    },
    {
     "type": "Upgrade",
     "towerName": "Dragon Slayer",
     "seqId": 7,
     "toLevel": 2,
     "t": 122.6,
     "wave": 13,
     "preWave": false
    },
    {
     "type": "Upgrade",
     "towerName": "Dragon Slayer",
     "seqId": 7,
     "toLevel": 3,
     "t": 173.6,
     "wave": 15,
     "preWave": false
    },
    {
     "type": "Upgrade",
     "towerName": "Orvann",
     "seqId": 2,
     "toLevel": 1,
     "t": 177.5,
     "wave": 15,
     "preWave": false
    },
    {
     "type": "Upgrade",
     "towerName": "Orvann",
     "seqId": 6,
     "toLevel": 1,
     "t": 178.1,
     "wave": 15,
     "preWave": false
    },
    {
     "type": "Upgrade",
     "towerName": "Orvann",
     "seqId": 2,
     "toLevel": 2,
     "t": 180.8,
     "wave": 15,
     "preWave": false
    },
    {
     "type": "Upgrade",
     "towerName": "Orvann",
     "seqId": 3,
     "toLevel": 1,
     "t": 182.3,
     "wave": 16,
     "preWave": false
    },
    {
     "type": "Upgrade",
     "towerName": "Orvann",
     "seqId": 2,
     "toLevel": 3,
     "t": 182.9,
     "wave": 16,
     "preWave": false
    },
    {
     "type": "Upgrade",
     "towerName": "Orvann",
     "seqId": 6,
     "toLevel": 2,
     "t": 190.7,
     "wave": 16,
     "preWave": false
    },
    {
     "type": "Upgrade",
     "towerName": "Orvann",
     "seqId": 3,
     "toLevel": 2,
     "t": 193.4,
     "wave": 16,
     "preWave": false
    },
    {
     "type": "Upgrade",
     "towerName": "Orvann",
     "seqId": 2,
     "toLevel": 4,
     "t": 203.3,
     "wave": 17,
     "preWave": false
    },
    {
     "type": "Upgrade",
     "towerName": "Orvann",
     "seqId": 6,
     "toLevel": 3,
     "t": 206.9,
     "wave": 17,
     "preWave": false
    },
    {
     "type": "Upgrade",
     "towerName": "Orvann",
     "seqId": 3,
     "toLevel": 3,
     "t": 211.1,
     "wave": 17,
     "preWave": false
    },
    {
     "type": "Upgrade",
     "towerName": "Orvann",
     "seqId": 6,
     "toLevel": 4,
     "t": 224.3,
     "wave": 18,
     "preWave": false
    },
    {
     "type": "Upgrade",
     "towerName": "Dragon Slayer",
     "seqId": 7,
     "toLevel": 4,
     "t": 258.5,
     "wave": 19,
     "preWave": false
    },
    {
     "type": "Upgrade",
     "towerName": "Dragon Slayer",
     "seqId": 7,
     "toLevel": 5,
     "t": 304.1,
     "wave": 22,
     "preWave": false
    },
    {
     "type": "Upgrade",
     "towerName": "Dragon Slayer",
     "seqId": 7,
     "toLevel": 6,
     "t": 357.8,
     "wave": 24,
     "preWave": false
    },
    {
     "type": "Upgrade",
     "towerName": "Orvann",
     "seqId": 3,
     "toLevel": 4,
     "t": 359.6,
     "wave": 24,
     "preWave": false
    },
    {
     "type": "Upgrade",
     "towerName": "Orvann",
     "seqId": 2,
     "toLevel": 5,
     "t": 366.8,
     "wave": 25,
     "preWave": false
    },
    {
     "type": "Upgrade",
     "towerName": "Orvann",
     "seqId": 6,
     "toLevel": 5,
     "t": 367.4,
     "wave": 25,
     "preWave": false
    },
    {
     "type": "Upgrade",
     "towerName": "Orvann",
     "seqId": 3,
     "toLevel": 5,
     "t": 377.9,
     "wave": 25,
     "preWave": false
    },
    {
     "type": "Upgrade",
     "towerName": "Dragon Slayer",
     "seqId": 7,
     "toLevel": 7,
     "t": 425.3,
     "wave": 27,
     "preWave": false
    },
    {
     "type": "Upgrade",
     "towerName": "Dr. Omega",
     "seqId": 1,
     "toLevel": 2,
     "t": 427.7,
     "wave": 27,
     "preWave": false
    },
    {
     "type": "Upgrade",
     "towerName": "Dr. Omega",
     "seqId": 4,
     "toLevel": 1,
     "t": 428.3,
     "wave": 27,
     "preWave": false
    },
    {
     "type": "Upgrade",
     "towerName": "Dr. Omega",
     "seqId": 1,
     "toLevel": 3,
     "t": 429.5,
     "wave": 28,
     "preWave": false
    },
    {
     "type": "Upgrade",
     "towerName": "Dr. Omega",
     "seqId": 1,
     "toLevel": 4,
     "t": 430.1,
     "wave": 28,
     "preWave": false
    },
    {
     "type": "Upgrade",
     "towerName": "Rose & Iron",
     "seqId": 5,
     "toLevel": 2,
     "t": 430.7,
     "wave": 28,
     "preWave": false
    },
    {
     "type": "Upgrade",
     "towerName": "Rose & Iron",
     "seqId": 5,
     "toLevel": 3,
     "t": 431.3,
     "wave": 28,
     "preWave": false
    },
    {
     "type": "Upgrade",
     "towerName": "Rose & Iron",
     "seqId": 5,
     "toLevel": 4,
     "t": 436.4,
     "wave": 28,
     "preWave": false
    },
    {
     "type": "Upgrade",
     "towerName": "Rose & Iron",
     "seqId": 5,
     "toLevel": 5,
     "t": 444.8,
     "wave": 28,
     "preWave": false
    },
    {
     "type": "Upgrade",
     "towerName": "Rose & Iron",
     "seqId": 5,
     "toLevel": 6,
     "t": 450.5,
     "wave": 29,
     "preWave": false
    },
    {
     "type": "Place",
     "towerName": "Rose & Iron",
     "seqId": 8,
     "x": 8.210845947265625,
     "y": -1.14,
     "z": -55.978240966796875,
     "t": 451.5,
     "wave": 29,
     "preWave": false
    },
    {
     "type": "Upgrade",
     "towerName": "Rose & Iron",
     "seqId": 8,
     "toLevel": 1,
     "t": 452.1,
     "wave": 29,
     "preWave": false
    },
    {
     "type": "Upgrade",
     "towerName": "Rose & Iron",
     "seqId": 8,
     "toLevel": 2,
     "t": 452.7,
     "wave": 29,
     "preWave": false
    },
    {
     "type": "Upgrade",
     "towerName": "Rose & Iron",
     "seqId": 8,
     "toLevel": 3,
     "t": 453.3,
     "wave": 29,
     "preWave": false
    },
    {
     "type": "Upgrade",
     "towerName": "Rose & Iron",
     "seqId": 8,
     "toLevel": 4,
     "t": 456.3,
     "wave": 29,
     "preWave": false
    },
    {
     "type": "Upgrade",
     "towerName": "Rose & Iron",
     "seqId": 8,
     "toLevel": 5,
     "t": 464.4,
     "wave": 29,
     "preWave": false
    },
    {
     "type": "Upgrade",
     "towerName": "Rose & Iron",
     "seqId": 8,
     "toLevel": 6,
     "t": 471.3,
     "wave": 30,
     "preWave": false
    },
    {
     "type": "Place",
     "towerName": "Frost Princess",
     "seqId": 9,
     "x": -3.789154052734375,
     "y": -1.14,
     "z": -67.47824096679688,
     "t": 472.3,
     "wave": 30,
     "preWave": false
    },
    {
     "type": "Upgrade",
     "towerName": "Frost Princess",
     "seqId": 9,
     "toLevel": 1,
     "t": 472.9,
     "wave": 30,
     "preWave": false
    },
    {
     "type": "Upgrade",
     "towerName": "Frost Princess",
     "seqId": 9,
     "toLevel": 2,
     "t": 473.5,
     "wave": 30,
     "preWave": false
    },
    {
     "type": "Upgrade",
     "towerName": "Frost Princess",
     "seqId": 9,
     "toLevel": 3,
     "t": 474.1,
     "wave": 30,
     "preWave": false
    },
    {
     "type": "Upgrade",
     "towerName": "Frost Princess",
     "seqId": 9,
     "toLevel": 4,
     "t": 475.6,
     "wave": 30,
     "preWave": false
    },
    {
     "type": "Upgrade",
     "towerName": "Frost Princess",
     "seqId": 9,
     "toLevel": 5,
     "t": 488.2,
     "wave": 30,
     "preWave": false
    },
    {
     "type": "Upgrade",
     "towerName": "Frost Princess",
     "seqId": 9,
     "toLevel": 6,
     "t": 492.4,
     "wave": 31,
     "preWave": false
    },
    {
     "type": "Place",
     "towerName": "Frost Princess",
     "seqId": 10,
     "x": -10.789154052734375,
     "y": -1.14,
     "z": -47.978240966796875,
     "t": 493.4,
     "wave": 31,
     "preWave": false
    },
    {
     "type": "Upgrade",
     "towerName": "Frost Princess",
     "seqId": 10,
     "toLevel": 1,
     "t": 494.6,
     "wave": 31,
     "preWave": false
    },
    {
     "type": "Upgrade",
     "towerName": "Frost Princess",
     "seqId": 10,
     "toLevel": 2,
     "t": 495.2,
     "wave": 31,
     "preWave": false
    },
    {
     "type": "Upgrade",
     "towerName": "Frost Princess",
     "seqId": 10,
     "toLevel": 3,
     "t": 497.3,
     "wave": 31,
     "preWave": false
    },
    {
     "type": "Upgrade",
     "towerName": "Frost Princess",
     "seqId": 10,
     "toLevel": 4,
     "t": 503.0,
     "wave": 31,
     "preWave": false
    },
    {
     "type": "Upgrade",
     "towerName": "Frost Princess",
     "seqId": 10,
     "toLevel": 5,
     "t": 513.2,
     "wave": 32,
     "preWave": false
    },
    {
     "type": "Upgrade",
     "towerName": "Frost Princess",
     "seqId": 10,
     "toLevel": 6,
     "t": 521.0,
     "wave": 32,
     "preWave": false
    },
    {
     "type": "Place",
     "towerName": "Frost Princess",
     "seqId": 11,
     "x": -14.789154052734375,
     "y": -1.14,
     "z": -51.978240966796875,
     "t": 522.6,
     "wave": 32,
     "preWave": false
    },
    {
     "type": "Upgrade",
     "towerName": "Frost Princess",
     "seqId": 11,
     "toLevel": 1,
     "t": 523.2,
     "wave": 32,
     "preWave": false
    },
    {
     "type": "Upgrade",
     "towerName": "Frost Princess",
     "seqId": 11,
     "toLevel": 2,
     "t": 525.3,
     "wave": 32,
     "preWave": false
    },
    {
     "type": "Upgrade",
     "towerName": "Frost Princess",
     "seqId": 11,
     "toLevel": 3,
     "t": 527.4,
     "wave": 32,
     "preWave": false
    },
    {
     "type": "Upgrade",
     "towerName": "Frost Princess",
     "seqId": 11,
     "toLevel": 4,
     "t": 530.7,
     "wave": 32,
     "preWave": false
    },
    {
     "type": "Upgrade",
     "towerName": "Frost Princess",
     "seqId": 11,
     "toLevel": 5,
     "t": 534.0,
     "wave": 33,
     "preWave": false
    },
    {
     "type": "Upgrade",
     "towerName": "Frost Princess",
     "seqId": 11,
     "toLevel": 6,
     "t": 536.7,
     "wave": 33,
     "preWave": false
    },
    {
     "type": "Upgrade",
     "towerName": "Dr. Omega",
     "seqId": 1,
     "toLevel": 5,
     "t": 542.4,
     "wave": 33,
     "preWave": false
    },
    {
     "type": "Upgrade",
     "towerName": "Dr. Omega",
     "seqId": 4,
     "toLevel": 2,
     "t": 543.6,
     "wave": 33,
     "preWave": false
    },
    {
     "type": "Upgrade",
     "towerName": "Dr. Omega",
     "seqId": 4,
     "toLevel": 3,
     "t": 544.5,
     "wave": 33,
     "preWave": false
    },
    {
     "type": "Upgrade",
     "towerName": "Dr. Omega",
     "seqId": 4,
     "toLevel": 4,
     "t": 546.3,
     "wave": 33,
     "preWave": false
    },
    {
     "type": "Upgrade",
     "towerName": "Dr. Omega",
     "seqId": 4,
     "toLevel": 5,
     "t": 549.0,
     "wave": 33,
     "preWave": false
    },
    {
     "type": "Place",
     "towerName": "Dr. Omega",
     "seqId": 12,
     "x": 6.710845947265625,
     "y": -1.14,
     "z": -50.978240966796875,
     "t": 552.1,
     "wave": 33,
     "preWave": false
    },
    {
     "type": "Upgrade",
     "towerName": "Dr. Omega",
     "seqId": 12,
     "toLevel": 1,
     "t": 552.7,
     "wave": 33,
     "preWave": false
    },
    {
     "type": "Upgrade",
     "towerName": "Dr. Omega",
     "seqId": 12,
     "toLevel": 2,
     "t": 553.3,
     "wave": 33,
     "preWave": false
    },
    {
     "type": "Upgrade",
     "towerName": "Dr. Omega",
     "seqId": 12,
     "toLevel": 3,
     "t": 554.2,
     "wave": 33,
     "preWave": false
    },
    {
     "type": "Upgrade",
     "towerName": "Dr. Omega",
     "seqId": 12,
     "toLevel": 4,
     "t": 554.8,
     "wave": 34,
     "preWave": false
    },
    {
     "type": "Upgrade",
     "towerName": "Dr. Omega",
     "seqId": 12,
     "toLevel": 5,
     "t": 555.4,
     "wave": 34,
     "preWave": false
    }
   ]
  }
 }
}

]==] },
	{ id = "NorthSpeed3_P3", playerSlot = 3, usernamePrefix = "S", revision = 1, json = [==[
{
 "settings": {
  "asapPlayback": true,
  "autoSkills": true,
  "autoSkipWave": true,
  "skipDelay": 0.1,
  "autoSpeed": 2,
  "autoReady": true,
  "bossAutoSellEnabled": false,
  "selectedGameplay": "NorthSpeed3_P3"
 },
 "gameplays": {
  "NorthSpeed3_P3": {
   "map": "2026 Christmas 1",
   "difficulty": "Hard",
   "waves": 35,
   "label": "NorthSpeed3_P3",
   "baseTime": 691.5,
   "recordedAt": 1797264456,
   "towers": {
    "Orvann": 3,
    "Galahad": 4,
    "Kitsune Samurai": 4,
    "Poseidon": 5,
    "Candy Knight": 4
   },
   "steps": [
    {
     "type": "Place",
     "towerName": "Orvann",
     "seqId": 1,
     "x": 13.210845947265625,
     "y": -1.14,
     "z": -37.478240966796875,
     "t": 0.0,
     "wave": 0,
     "preWave": true
    },
    {
     "type": "Place",
     "towerName": "Orvann",
     "seqId": 2,
     "x": 8.210845947265625,
     "y": -1.14,
     "z": -35.978240966796875,
     "t": 0.9,
     "wave": 1,
     "preWave": false
    },
    {
     "type": "Place",
     "towerName": "Orvann",
     "seqId": 3,
     "x": 6.210845947265625,
     "y": -1.14,
     "z": -33.478240966796875,
     "t": 7.0,
     "wave": 2,
     "preWave": false
    },
    {
     "type": "Place",
     "towerName": "Galahad",
     "seqId": 4,
     "x": -2.789154052734375,
     "y": -1.14,
     "z": -52.978240966796875,
     "t": 14.6,
     "wave": 3,
     "preWave": false
    },
    {
     "type": "Upgrade",
     "towerName": "Galahad",
     "seqId": 4,
     "toLevel": 1,
     "t": 32.9,
     "wave": 6,
     "preWave": false
    },
    {
     "type": "Upgrade",
     "towerName": "Galahad",
     "seqId": 4,
     "toLevel": 2,
     "t": 63.8,
     "wave": 9,
     "preWave": false
    },
    {
     "type": "Upgrade",
     "towerName": "Orvann",
     "seqId": 1,
     "toLevel": 1,
     "t": 70.1,
     "wave": 9,
     "preWave": false
    },
    {
     "type": "Upgrade",
     "towerName": "Orvann",
     "seqId": 2,
     "toLevel": 1,
     "t": 71.0,
     "wave": 9,
     "preWave": false
    },
    {
     "type": "Upgrade",
     "towerName": "Orvann",
     "seqId": 3,
     "toLevel": 1,
     "t": 71.9,
     "wave": 10,
     "preWave": false
    },
    {
     "type": "Upgrade",
     "towerName": "Orvann",
     "seqId": 1,
     "toLevel": 2,
     "t": 72.5,
     "wave": 10,
     "preWave": false
    },
    {
     "type": "Upgrade",
     "towerName": "Orvann",
     "seqId": 2,
     "toLevel": 2,
     "t": 80.6,
     "wave": 10,
     "preWave": false
    },
    {
     "type": "Upgrade",
     "towerName": "Orvann",
     "seqId": 3,
     "toLevel": 2,
     "t": 87.8,
     "wave": 11,
     "preWave": false
    },
    {
     "type": "Upgrade",
     "towerName": "Galahad",
     "seqId": 4,
     "toLevel": 3,
     "t": 122.6,
     "wave": 13,
     "preWave": false
    },
    {
     "type": "Upgrade",
     "towerName": "Orvann",
     "seqId": 1,
     "toLevel": 3,
     "t": 123.2,
     "wave": 13,
     "preWave": false
    },
    {
     "type": "Upgrade",
     "towerName": "Orvann",
     "seqId": 2,
     "toLevel": 3,
     "t": 136.4,
     "wave": 13,
     "preWave": false
    },
    {
     "type": "Upgrade",
     "towerName": "Orvann",
     "seqId": 3,
     "toLevel": 3,
     "t": 142.1,
     "wave": 14,
     "preWave": false
    },
    {
     "type": "Upgrade",
     "towerName": "Galahad",
     "seqId": 4,
     "toLevel": 4,
     "t": 182.3,
     "wave": 16,
     "preWave": false
    },
    {
     "type": "Upgrade",
     "towerName": "Galahad",
     "seqId": 4,
     "toLevel": 5,
     "t": 228.5,
     "wave": 18,
     "preWave": false
    },
    {
     "type": "Upgrade",
     "towerName": "Orvann",
     "seqId": 1,
     "toLevel": 4,
     "t": 238.1,
     "wave": 18,
     "preWave": false
    },
    {
     "type": "Upgrade",
     "towerName": "Orvann",
     "seqId": 2,
     "toLevel": 4,
     "t": 241.4,
     "wave": 19,
     "preWave": false
    },
    {
     "type": "Upgrade",
     "towerName": "Orvann",
     "seqId": 3,
     "toLevel": 4,
     "t": 242.0,
     "wave": 19,
     "preWave": false
    },
    {
     "type": "Upgrade",
     "towerName": "Orvann",
     "seqId": 1,
     "toLevel": 5,
     "t": 261.8,
     "wave": 20,
     "preWave": false
    },
    {
     "type": "Upgrade",
     "towerName": "Orvann",
     "seqId": 2,
     "toLevel": 5,
     "t": 262.4,
     "wave": 20,
     "preWave": false
    },
    {
     "type": "Upgrade",
     "towerName": "Orvann",
     "seqId": 3,
     "toLevel": 5,
     "t": 272.0,
     "wave": 20,
     "preWave": false
    },
    {
     "type": "Place",
     "towerName": "Kitsune Samurai",
     "seqId": 5,
     "x": 8.710845947265625,
     "y": -1.14,
     "z": -44.978240966796875,
     "t": 275.4,
     "wave": 20,
     "preWave": false
    },
    {
     "type": "Upgrade",
     "towerName": "Kitsune Samurai",
     "seqId": 5,
     "toLevel": 1,
     "t": 283.2,
     "wave": 21,
     "preWave": false
    },
    {
     "type": "Upgrade",
     "towerName": "Kitsune Samurai",
     "seqId": 5,
     "toLevel": 2,
     "t": 283.8,
     "wave": 21,
     "preWave": false
    },
    {
     "type": "Upgrade",
     "towerName": "Kitsune Samurai",
     "seqId": 5,
     "toLevel": 3,
     "t": 292.8,
     "wave": 21,
     "preWave": false
    },
    {
     "type": "Upgrade",
     "towerName": "Kitsune Samurai",
     "seqId": 5,
     "toLevel": 4,
     "t": 304.2,
     "wave": 22,
     "preWave": false
    },
    {
     "type": "Upgrade",
     "towerName": "Kitsune Samurai",
     "seqId": 5,
     "toLevel": 5,
     "t": 330.3,
     "wave": 23,
     "preWave": false
    },
    {
     "type": "Place",
     "towerName": "Poseidon",
     "seqId": 6,
     "x": 5.710845947265625,
     "y": -1.14,
     "z": -65.47824096679688,
     "t": 332.5,
     "wave": 23,
     "preWave": false
    },
    {
     "type": "Upgrade",
     "towerName": "Poseidon",
     "seqId": 6,
     "toLevel": 1,
     "t": 333.1,
     "wave": 23,
     "preWave": false
    },
    {
     "type": "Upgrade",
     "towerName": "Poseidon",
     "seqId": 6,
     "toLevel": 2,
     "t": 336.1,
     "wave": 23,
     "preWave": false
    },
    {
     "type": "Upgrade",
     "towerName": "Poseidon",
     "seqId": 6,
     "toLevel": 3,
     "t": 341.8,
     "wave": 23,
     "preWave": false
    },
    {
     "type": "Upgrade",
     "towerName": "Poseidon",
     "seqId": 6,
     "toLevel": 4,
     "t": 346.0,
     "wave": 24,
     "preWave": false
    },
    {
     "type": "Upgrade",
     "towerName": "Poseidon",
     "seqId": 6,
     "toLevel": 5,
     "t": 357.1,
     "wave": 24,
     "preWave": false
    },
    {
     "type": "Place",
     "towerName": "Candy Knight",
     "seqId": 7,
     "x": 2.710845947265625,
     "y": -1.14,
     "z": -41.478240966796875,
     "t": 358.1,
     "wave": 24,
     "preWave": false
    },
    {
     "type": "Upgrade",
     "towerName": "Candy Knight",
     "seqId": 7,
     "toLevel": 1,
     "t": 359.3,
     "wave": 24,
     "preWave": false
    },
    {
     "type": "Upgrade",
     "towerName": "Candy Knight",
     "seqId": 7,
     "toLevel": 2,
     "t": 359.9,
     "wave": 24,
     "preWave": false
    },
    {
     "type": "Upgrade",
     "towerName": "Candy Knight",
     "seqId": 7,
     "toLevel": 3,
     "t": 360.5,
     "wave": 24,
     "preWave": false
    },
    {
     "type": "Upgrade",
     "towerName": "Candy Knight",
     "seqId": 7,
     "toLevel": 4,
     "t": 366.8,
     "wave": 25,
     "preWave": false
    },
    {
     "type": "Upgrade",
     "towerName": "Candy Knight",
     "seqId": 7,
     "toLevel": 5,
     "t": 367.4,
     "wave": 25,
     "preWave": false
    },
    {
     "type": "Place",
     "towerName": "Kitsune Samurai",
     "seqId": 8,
     "x": -12.789154052734375,
     "y": -1.14,
     "z": -61.978240966796875,
     "t": 368.4,
     "wave": 25,
     "preWave": false
    },
    {
     "type": "Upgrade",
     "towerName": "Kitsune Samurai",
     "seqId": 8,
     "toLevel": 1,
     "t": 369.0,
     "wave": 25,
     "preWave": false
    },
    {
     "type": "Upgrade",
     "towerName": "Kitsune Samurai",
     "seqId": 8,
     "toLevel": 2,
     "t": 370.5,
     "wave": 25,
     "preWave": false
    },
    {
     "type": "Upgrade",
     "towerName": "Kitsune Samurai",
     "seqId": 8,
     "toLevel": 3,
     "t": 383.1,
     "wave": 25,
     "preWave": false
    },
    {
     "type": "Upgrade",
     "towerName": "Kitsune Samurai",
     "seqId": 8,
     "toLevel": 4,
     "t": 387.9,
     "wave": 26,
     "preWave": false
    },
    {
     "type": "Upgrade",
     "towerName": "Kitsune Samurai",
     "seqId": 8,
     "toLevel": 5,
     "t": 408.6,
     "wave": 27,
     "preWave": false
    },
    {
     "type": "Place",
     "towerName": "Galahad",
     "seqId": 9,
     "x": -12.789154052734375,
     "y": -1.14,
     "z": -54.478240966796875,
     "t": 409.6,
     "wave": 27,
     "preWave": false
    },
    {
     "type": "Upgrade",
     "towerName": "Galahad",
     "seqId": 9,
     "toLevel": 1,
     "t": 410.2,
     "wave": 27,
     "preWave": false
    },
    {
     "type": "Upgrade",
     "towerName": "Galahad",
     "seqId": 9,
     "toLevel": 2,
     "t": 410.8,
     "wave": 27,
     "preWave": false
    },
    {
     "type": "Upgrade",
     "towerName": "Galahad",
     "seqId": 9,
     "toLevel": 3,
     "t": 418.9,
     "wave": 27,
     "preWave": false
    },
    {
     "type": "Upgrade",
     "towerName": "Galahad",
     "seqId": 9,
     "toLevel": 4,
     "t": 428.5,
     "wave": 27,
     "preWave": false
    },
    {
     "type": "Upgrade",
     "towerName": "Galahad",
     "seqId": 9,
     "toLevel": 5,
     "t": 434.8,
     "wave": 28,
     "preWave": false
    },
    {
     "type": "Place",
     "towerName": "Poseidon",
     "seqId": 10,
     "x": 5.210845947265625,
     "y": -1.14,
     "z": -57.478240966796875,
     "t": 435.8,
     "wave": 28,
     "preWave": false
    },
    {
     "type": "Upgrade",
     "towerName": "Poseidon",
     "seqId": 10,
     "toLevel": 1,
     "t": 436.4,
     "wave": 28,
     "preWave": false
    },
    {
     "type": "Upgrade",
     "towerName": "Poseidon",
     "seqId": 10,
     "toLevel": 2,
     "t": 437.6,
     "wave": 28,
     "preWave": false
    },
    {
     "type": "Upgrade",
     "towerName": "Poseidon",
     "seqId": 10,
     "toLevel": 3,
     "t": 444.5,
     "wave": 28,
     "preWave": false
    },
    {
     "type": "Upgrade",
     "towerName": "Poseidon",
     "seqId": 10,
     "toLevel": 4,
     "t": 448.1,
     "wave": 28,
     "preWave": false
    },
    {
     "type": "Upgrade",
     "towerName": "Poseidon",
     "seqId": 10,
     "toLevel": 5,
     "t": 450.5,
     "wave": 29,
     "preWave": false
    },
    {
     "type": "Place",
     "towerName": "Candy Knight",
     "seqId": 11,
     "x": -0.789154052734375,
     "y": -1.14,
     "z": -42.978240966796875,
     "t": 451.5,
     "wave": 29,
     "preWave": false
    },
    {
     "type": "Upgrade",
     "towerName": "Candy Knight",
     "seqId": 11,
     "toLevel": 1,
     "t": 452.1,
     "wave": 29,
     "preWave": false
    },
    {
     "type": "Upgrade",
     "towerName": "Candy Knight",
     "seqId": 11,
     "toLevel": 2,
     "t": 452.7,
     "wave": 29,
     "preWave": false
    },
    {
     "type": "Upgrade",
     "towerName": "Candy Knight",
     "seqId": 11,
     "toLevel": 3,
     "t": 453.6,
     "wave": 29,
     "preWave": false
    },
    {
     "type": "Upgrade",
     "towerName": "Candy Knight",
     "seqId": 11,
     "toLevel": 4,
     "t": 456.3,
     "wave": 29,
     "preWave": false
    },
    {
     "type": "Upgrade",
     "towerName": "Candy Knight",
     "seqId": 11,
     "toLevel": 5,
     "t": 462.6,
     "wave": 29,
     "preWave": false
    },
    {
     "type": "Place",
     "towerName": "Kitsune Samurai",
     "seqId": 12,
     "x": 11.210845947265625,
     "y": -1.14,
     "z": -59.978240966796875,
     "t": 463.6,
     "wave": 29,
     "preWave": false
    },
    {
     "type": "Upgrade",
     "towerName": "Kitsune Samurai",
     "seqId": 12,
     "toLevel": 1,
     "t": 464.2,
     "wave": 29,
     "preWave": false
    },
    {
     "type": "Upgrade",
     "towerName": "Kitsune Samurai",
     "seqId": 12,
     "toLevel": 2,
     "t": 465.7,
     "wave": 29,
     "preWave": false
    },
    {
     "type": "Upgrade",
     "towerName": "Kitsune Samurai",
     "seqId": 12,
     "toLevel": 3,
     "t": 471.4,
     "wave": 30,
     "preWave": false
    },
    {
     "type": "Upgrade",
     "towerName": "Kitsune Samurai",
     "seqId": 12,
     "toLevel": 4,
     "t": 475.6,
     "wave": 30,
     "preWave": false
    },
    {
     "type": "Upgrade",
     "towerName": "Kitsune Samurai",
     "seqId": 12,
     "toLevel": 5,
     "t": 492.4,
     "wave": 31,
     "preWave": false
    },
    {
     "type": "Place",
     "towerName": "Poseidon",
     "seqId": 13,
     "x": -10.789154052734375,
     "y": -1.14,
     "z": -51.978240966796875,
     "t": 493.4,
     "wave": 31,
     "preWave": false
    },
    {
     "type": "Upgrade",
     "towerName": "Poseidon",
     "seqId": 13,
     "toLevel": 1,
     "t": 494.0,
     "wave": 31,
     "preWave": false
    },
    {
     "type": "Upgrade",
     "towerName": "Poseidon",
     "seqId": 13,
     "toLevel": 2,
     "t": 494.6,
     "wave": 31,
     "preWave": false
    },
    {
     "type": "Upgrade",
     "towerName": "Poseidon",
     "seqId": 13,
     "toLevel": 3,
     "t": 495.2,
     "wave": 31,
     "preWave": false
    },
    {
     "type": "Upgrade",
     "towerName": "Poseidon",
     "seqId": 13,
     "toLevel": 4,
     "t": 495.8,
     "wave": 31,
     "preWave": false
    },
    {
     "type": "Upgrade",
     "towerName": "Poseidon",
     "seqId": 13,
     "toLevel": 5,
     "t": 503.0,
     "wave": 31,
     "preWave": false
    },
    {
     "type": "Place",
     "towerName": "Candy Knight",
     "seqId": 14,
     "x": 11.210845947265625,
     "y": -1.14,
     "z": -42.978240966796875,
     "t": 504.0,
     "wave": 31,
     "preWave": false
    },
    {
     "type": "Upgrade",
     "towerName": "Candy Knight",
     "seqId": 14,
     "toLevel": 1,
     "t": 504.6,
     "wave": 31,
     "preWave": false
    },
    {
     "type": "Upgrade",
     "towerName": "Candy Knight",
     "seqId": 14,
     "toLevel": 2,
     "t": 505.2,
     "wave": 31,
     "preWave": false
    },
    {
     "type": "Upgrade",
     "towerName": "Candy Knight",
     "seqId": 14,
     "toLevel": 3,
     "t": 508.2,
     "wave": 31,
     "preWave": false
    },
    {
     "type": "Upgrade",
     "towerName": "Candy Knight",
     "seqId": 14,
     "toLevel": 4,
     "t": 513.3,
     "wave": 32,
     "preWave": false
    },
    {
     "type": "Upgrade",
     "towerName": "Candy Knight",
     "seqId": 14,
     "toLevel": 5,
     "t": 513.9,
     "wave": 32,
     "preWave": false
    },
    {
     "type": "Place",
     "towerName": "Kitsune Samurai",
     "seqId": 15,
     "x": -8.289154052734375,
     "y": -1.14,
     "z": -49.978240966796875,
     "t": 514.9,
     "wave": 32,
     "preWave": false
    },
    {
     "type": "Upgrade",
     "towerName": "Kitsune Samurai",
     "seqId": 15,
     "toLevel": 1,
     "t": 515.5,
     "wave": 32,
     "preWave": false
    },
    {
     "type": "Upgrade",
     "towerName": "Kitsune Samurai",
     "seqId": 15,
     "toLevel": 2,
     "t": 516.1,
     "wave": 32,
     "preWave": false
    },
    {
     "type": "Upgrade",
     "towerName": "Kitsune Samurai",
     "seqId": 15,
     "toLevel": 3,
     "t": 520.9,
     "wave": 32,
     "preWave": false
    },
    {
     "type": "Upgrade",
     "towerName": "Kitsune Samurai",
     "seqId": 15,
     "toLevel": 4,
     "t": 530.8,
     "wave": 32,
     "preWave": false
    },
    {
     "type": "Upgrade",
     "towerName": "Kitsune Samurai",
     "seqId": 15,
     "toLevel": 5,
     "t": 534.1,
     "wave": 33,
     "preWave": false
    },
    {
     "type": "Place",
     "towerName": "Poseidon",
     "seqId": 16,
     "x": -11.789154052734375,
     "y": -1.14,
     "z": -65.97824096679688,
     "t": 535.1,
     "wave": 33,
     "preWave": false
    },
    {
     "type": "Upgrade",
     "towerName": "Poseidon",
     "seqId": 16,
     "toLevel": 1,
     "t": 535.7,
     "wave": 33,
     "preWave": false
    },
    {
     "type": "Upgrade",
     "towerName": "Poseidon",
     "seqId": 16,
     "toLevel": 2,
     "t": 536.3,
     "wave": 33,
     "preWave": false
    },
    {
     "type": "Upgrade",
     "towerName": "Poseidon",
     "seqId": 16,
     "toLevel": 3,
     "t": 536.9,
     "wave": 33,
     "preWave": false
    },
    {
     "type": "Upgrade",
     "towerName": "Poseidon",
     "seqId": 16,
     "toLevel": 4,
     "t": 538.1,
     "wave": 33,
     "preWave": false
    },
    {
     "type": "Upgrade",
     "towerName": "Poseidon",
     "seqId": 16,
     "toLevel": 5,
     "t": 545.9,
     "wave": 33,
     "preWave": false
    },
    {
     "type": "Place",
     "towerName": "Candy Knight",
     "seqId": 17,
     "x": -5.289154052734375,
     "y": -1.14,
     "z": -50.978240966796875,
     "t": 546.9,
     "wave": 33,
     "preWave": false
    },
    {
     "type": "Upgrade",
     "towerName": "Candy Knight",
     "seqId": 17,
     "toLevel": 1,
     "t": 547.5,
     "wave": 33,
     "preWave": false
    },
    {
     "type": "Upgrade",
     "towerName": "Candy Knight",
     "seqId": 17,
     "toLevel": 2,
     "t": 548.1,
     "wave": 33,
     "preWave": false
    },
    {
     "type": "Upgrade",
     "towerName": "Candy Knight",
     "seqId": 17,
     "toLevel": 3,
     "t": 548.7,
     "wave": 33,
     "preWave": false
    },
    {
     "type": "Upgrade",
     "towerName": "Candy Knight",
     "seqId": 17,
     "toLevel": 4,
     "t": 549.3,
     "wave": 33,
     "preWave": false
    },
    {
     "type": "Upgrade",
     "towerName": "Candy Knight",
     "seqId": 17,
     "toLevel": 5,
     "t": 551.4,
     "wave": 33,
     "preWave": false
    },
    {
     "type": "Place",
     "towerName": "Poseidon",
     "seqId": 18,
     "x": 2.210845947265625,
     "y": -1.14,
     "z": -64.97824096679688,
     "t": 552.4,
     "wave": 33,
     "preWave": false
    },
    {
     "type": "Upgrade",
     "towerName": "Poseidon",
     "seqId": 18,
     "toLevel": 1,
     "t": 553.0,
     "wave": 33,
     "preWave": false
    },
    {
     "type": "Upgrade",
     "towerName": "Poseidon",
     "seqId": 18,
     "toLevel": 2,
     "t": 553.6,
     "wave": 33,
     "preWave": false
    },
    {
     "type": "Upgrade",
     "towerName": "Poseidon",
     "seqId": 18,
     "toLevel": 3,
     "t": 554.2,
     "wave": 33,
     "preWave": false
    },
    {
     "type": "Upgrade",
     "towerName": "Poseidon",
     "seqId": 18,
     "toLevel": 4,
     "t": 555.1,
     "wave": 34,
     "preWave": false
    },
    {
     "type": "Upgrade",
     "towerName": "Poseidon",
     "seqId": 18,
     "toLevel": 5,
     "t": 557.2,
     "wave": 34,
     "preWave": false
    },
    {
     "type": "Place",
     "towerName": "Galahad",
     "seqId": 19,
     "x": -8.789154052734375,
     "y": -1.14,
     "z": -67.47824096679688,
     "t": 560.3,
     "wave": 34,
     "preWave": false
    },
    {
     "type": "Upgrade",
     "towerName": "Galahad",
     "seqId": 19,
     "toLevel": 1,
     "t": 560.9,
     "wave": 34,
     "preWave": false
    },
    {
     "type": "Upgrade",
     "towerName": "Galahad",
     "seqId": 19,
     "toLevel": 2,
     "t": 561.8,
     "wave": 34,
     "preWave": false
    },
    {
     "type": "Upgrade",
     "towerName": "Galahad",
     "seqId": 19,
     "toLevel": 3,
     "t": 563.0,
     "wave": 34,
     "preWave": false
    },
    {
     "type": "Upgrade",
     "towerName": "Galahad",
     "seqId": 19,
     "toLevel": 4,
     "t": 566.6,
     "wave": 34,
     "preWave": false
    },
    {
     "type": "Upgrade",
     "towerName": "Galahad",
     "seqId": 19,
     "toLevel": 5,
     "t": 570.5,
     "wave": 34,
     "preWave": false
    },
    {
     "type": "Place",
     "towerName": "Galahad",
     "seqId": 20,
     "x": -6.289154052734375,
     "y": -1.14,
     "z": -65.47824096679688,
     "t": 571.5,
     "wave": 34,
     "preWave": false
    },
    {
     "type": "Upgrade",
     "towerName": "Galahad",
     "seqId": 20,
     "toLevel": 1,
     "t": 572.1,
     "wave": 34,
     "preWave": false
    },
    {
     "type": "Upgrade",
     "towerName": "Galahad",
     "seqId": 20,
     "toLevel": 2,
     "t": 573.3,
     "wave": 34,
     "preWave": false
    },
    {
     "type": "Upgrade",
     "towerName": "Galahad",
     "seqId": 20,
     "toLevel": 3,
     "t": 575.4,
     "wave": 35,
     "preWave": false
    },
    {
     "type": "Upgrade",
     "towerName": "Galahad",
     "seqId": 20,
     "toLevel": 4,
     "t": 576.0,
     "wave": 35,
     "preWave": false
    },
    {
     "type": "Upgrade",
     "towerName": "Galahad",
     "seqId": 20,
     "toLevel": 5,
     "t": 586.2,
     "wave": 35,
     "preWave": false
    }
   ]
  }
 }
}

]==] },
	{ id = "RaidHard3_P1", playerSlot = 1, usernamePrefix = "I", revision = 1, json = [==[
{
 "settings": {
  "asapPlayback": true,
  "autoSkills": true,
  "autoSpeed": 2,
  "autoReady": true,
  "bossAutoSellEnabled": false,
  "selectedGameplay": "RaidHard3_P1",
  "autoMatchStage": false
 },
 "gameplays": {
  "RaidHard3_P1": {
   "map": "Raid",
   "difficulty": "Hard",
   "waves": 55,
   "label": "RaidHard3_P1",
   "baseTime": 1747.8333416771159,
   "recordedAt": 1797269861,
   "towers": {
    "Dr. Omega": 3,
    "Orvann": 3,
    "Galahad": 4,
    "Poseidon (Lord)": 4,
    "Saint (Fallen)": 2
   },
   "steps": [
    {
     "type": "Place",
     "towerName": "Dr. Omega",
     "seqId": 1,
     "x": 2.7191848754882812,
     "y": 0.078,
     "z": -1.2348785400390625,
     "t": 0.0,
     "wave": 0,
     "preWave": true
    },
    {
     "type": "Place",
     "towerName": "Dr. Omega",
     "seqId": 2,
     "x": -1.7808151245117188,
     "y": 0.078,
     "z": -2.2348785400390625,
     "t": 54.2709,
     "wave": 3,
     "preWave": false
    },
    {
     "type": "Upgrade",
     "towerName": "Dr. Omega",
     "seqId": 1,
     "toLevel": 1,
     "t": 85.5032,
     "wave": 5,
     "preWave": false
    },
    {
     "type": "Place",
     "towerName": "Dr. Omega",
     "seqId": 3,
     "x": 5.719184875488281,
     "y": 0.078,
     "z": -2.7348785400390625,
     "t": 97.6922,
     "wave": 5,
     "preWave": false
    },
    {
     "type": "Place",
     "towerName": "Orvann",
     "seqId": 4,
     "x": -29.78081512451172,
     "y": 0.077,
     "z": -13.234878540039062,
     "t": 100.0204,
     "wave": 5,
     "preWave": false
    },
    {
     "type": "Place",
     "towerName": "Orvann",
     "seqId": 5,
     "x": -30.78081512451172,
     "y": 0.077,
     "z": -10.234878540039062,
     "t": 107.1223,
     "wave": 6,
     "preWave": false
    },
    {
     "type": "Place",
     "towerName": "Orvann",
     "seqId": 6,
     "x": -32.78081512451172,
     "y": 0.077,
     "z": -14.234878540039062,
     "t": 107.8893,
     "wave": 6,
     "preWave": false
    },
    {
     "type": "Upgrade",
     "towerName": "Orvann",
     "seqId": 4,
     "toLevel": 1,
     "t": 112.0961,
     "wave": 6,
     "preWave": false
    },
    {
     "type": "Upgrade",
     "towerName": "Orvann",
     "seqId": 5,
     "toLevel": 1,
     "t": 118.9832,
     "wave": 6,
     "preWave": false
    },
    {
     "type": "Upgrade",
     "towerName": "Orvann",
     "seqId": 6,
     "toLevel": 1,
     "t": 127.9764,
     "wave": 7,
     "preWave": false
    },
    {
     "type": "Upgrade",
     "towerName": "Dr. Omega",
     "seqId": 2,
     "toLevel": 1,
     "t": 131.2773,
     "wave": 7,
     "preWave": false
    },
    {
     "type": "Upgrade",
     "towerName": "Dr. Omega",
     "seqId": 3,
     "toLevel": 1,
     "t": 145.9995,
     "wave": 7,
     "preWave": false
    },
    {
     "type": "Upgrade",
     "towerName": "Orvann",
     "seqId": 4,
     "toLevel": 2,
     "t": 149.3368,
     "wave": 8,
     "preWave": false
    },
    {
     "type": "Upgrade",
     "towerName": "Orvann",
     "seqId": 5,
     "toLevel": 2,
     "t": 155.0269,
     "wave": 8,
     "preWave": false
    },
    {
     "type": "Upgrade",
     "towerName": "Orvann",
     "seqId": 6,
     "toLevel": 2,
     "t": 161.6305,
     "wave": 8,
     "preWave": false
    },
    {
     "type": "Upgrade",
     "towerName": "Dr. Omega",
     "seqId": 1,
     "toLevel": 2,
     "t": 170.6264,
     "wave": 9,
     "preWave": false
    },
    {
     "type": "Upgrade",
     "towerName": "Dr. Omega",
     "seqId": 1,
     "toLevel": 3,
     "t": 191.9831,
     "wave": 10,
     "preWave": false
    },
    {
     "type": "Upgrade",
     "towerName": "Orvann",
     "seqId": 4,
     "toLevel": 3,
     "t": 192.6217,
     "wave": 10,
     "preWave": false
    },
    {
     "type": "Upgrade",
     "towerName": "Orvann",
     "seqId": 5,
     "toLevel": 3,
     "t": 202.8302,
     "wave": 10,
     "preWave": false
    },
    {
     "type": "Upgrade",
     "towerName": "Orvann",
     "seqId": 6,
     "toLevel": 3,
     "t": 213.0539,
     "wave": 11,
     "preWave": false
    },
    {
     "type": "Upgrade",
     "towerName": "Orvann",
     "seqId": 4,
     "toLevel": 4,
     "t": 219.0621,
     "wave": 11,
     "preWave": false
    },
    {
     "type": "Upgrade",
     "towerName": "Orvann",
     "seqId": 5,
     "toLevel": 4,
     "t": 234.3563,
     "wave": 12,
     "preWave": false
    },
    {
     "type": "Upgrade",
     "towerName": "Orvann",
     "seqId": 6,
     "toLevel": 4,
     "t": 234.9735,
     "wave": 12,
     "preWave": false
    },
    {
     "type": "Upgrade",
     "towerName": "Orvann",
     "seqId": 4,
     "toLevel": 5,
     "t": 255.6216,
     "wave": 13,
     "preWave": false
    },
    {
     "type": "Upgrade",
     "towerName": "Orvann",
     "seqId": 5,
     "toLevel": 5,
     "t": 270.9454,
     "wave": 13,
     "preWave": false
    },
    {
     "type": "Upgrade",
     "towerName": "Orvann",
     "seqId": 6,
     "toLevel": 5,
     "t": 276.6777,
     "wave": 14,
     "preWave": false
    },
    {
     "type": "Upgrade",
     "towerName": "Dr. Omega",
     "seqId": 2,
     "toLevel": 2,
     "t": 277.3315,
     "wave": 14,
     "preWave": false
    },
    {
     "type": "Upgrade",
     "towerName": "Dr. Omega",
     "seqId": 2,
     "toLevel": 3,
     "t": 282.1148,
     "wave": 14,
     "preWave": false
    },
    {
     "type": "Upgrade",
     "towerName": "Dr. Omega",
     "seqId": 3,
     "toLevel": 2,
     "t": 294.7025,
     "wave": 14,
     "preWave": false
    },
    {
     "type": "Upgrade",
     "towerName": "Dr. Omega",
     "seqId": 3,
     "toLevel": 3,
     "t": 297.9779,
     "wave": 15,
     "preWave": false
    },
    {
     "type": "Place",
     "towerName": "Galahad",
     "seqId": 7,
     "x": -7.280815124511719,
     "y": 0.078,
     "z": -19.234878540039062,
     "t": 299.2231,
     "wave": 15,
     "preWave": false
    },
    {
     "type": "Upgrade",
     "towerName": "Galahad",
     "seqId": 7,
     "toLevel": 1,
     "t": 299.8076,
     "wave": 15,
     "preWave": false
    },
    {
     "type": "Upgrade",
     "towerName": "Galahad",
     "seqId": 7,
     "toLevel": 2,
     "t": 300.3539,
     "wave": 15,
     "preWave": false
    },
    {
     "type": "Upgrade",
     "towerName": "Galahad",
     "seqId": 7,
     "toLevel": 3,
     "t": 319.2867,
     "wave": 16,
     "preWave": false
    },
    {
     "type": "Place",
     "towerName": "Galahad",
     "seqId": 8,
     "x": -5.280815124511719,
     "y": 0.078,
     "z": -22.734878540039062,
     "t": 320.1475,
     "wave": 16,
     "preWave": false
    },
    {
     "type": "Upgrade",
     "towerName": "Galahad",
     "seqId": 8,
     "toLevel": 1,
     "t": 320.7987,
     "wave": 16,
     "preWave": false
    },
    {
     "type": "Upgrade",
     "towerName": "Galahad",
     "seqId": 8,
     "toLevel": 2,
     "t": 321.4023,
     "wave": 16,
     "preWave": false
    },
    {
     "type": "Upgrade",
     "towerName": "Galahad",
     "seqId": 8,
     "toLevel": 3,
     "t": 340.615,
     "wave": 17,
     "preWave": false
    },
    {
     "type": "Place",
     "towerName": "Galahad",
     "seqId": 9,
     "x": -10.280815124511719,
     "y": 0.078,
     "z": -20.234878540039062,
     "t": 341.7679,
     "wave": 17,
     "preWave": false
    },
    {
     "type": "Upgrade",
     "towerName": "Galahad",
     "seqId": 9,
     "toLevel": 1,
     "t": 342.3108,
     "wave": 17,
     "preWave": false
    },
    {
     "type": "Upgrade",
     "towerName": "Galahad",
     "seqId": 9,
     "toLevel": 2,
     "t": 342.9411,
     "wave": 17,
     "preWave": false
    },
    {
     "type": "Upgrade",
     "towerName": "Galahad",
     "seqId": 9,
     "toLevel": 3,
     "t": 361.8504,
     "wave": 18,
     "preWave": false
    },
    {
     "type": "Place",
     "towerName": "Galahad",
     "seqId": 10,
     "x": -4.280815124511719,
     "y": 0.078,
     "z": -17.734878540039062,
     "t": 362.9278,
     "wave": 18,
     "preWave": false
    },
    {
     "type": "Upgrade",
     "towerName": "Galahad",
     "seqId": 10,
     "toLevel": 1,
     "t": 363.5783,
     "wave": 18,
     "preWave": false
    },
    {
     "type": "Upgrade",
     "towerName": "Galahad",
     "seqId": 10,
     "toLevel": 2,
     "t": 364.2058,
     "wave": 18,
     "preWave": false
    },
    {
     "type": "Upgrade",
     "towerName": "Galahad",
     "seqId": 10,
     "toLevel": 3,
     "t": 383.0475,
     "wave": 19,
     "preWave": false
    },
    {
     "type": "Place",
     "towerName": "Poseidon (Lord)",
     "seqId": 11,
     "x": 2.2191848754882812,
     "y": 0.078,
     "z": -18.234878540039062,
     "t": 384.1264,
     "wave": 19,
     "preWave": false
    },
    {
     "type": "Upgrade",
     "towerName": "Poseidon (Lord)",
     "seqId": 11,
     "toLevel": 1,
     "t": 384.7232,
     "wave": 19,
     "preWave": false
    },
    {
     "type": "Upgrade",
     "towerName": "Poseidon (Lord)",
     "seqId": 11,
     "toLevel": 2,
     "t": 385.3671,
     "wave": 19,
     "preWave": false
    },
    {
     "type": "Upgrade",
     "towerName": "Poseidon (Lord)",
     "seqId": 11,
     "toLevel": 3,
     "t": 392.2239,
     "wave": 19,
     "preWave": false
    },
    {
     "type": "Place",
     "towerName": "Poseidon (Lord)",
     "seqId": 12,
     "x": 1.2191848754882812,
     "y": 0.078,
     "z": -15.234878540039062,
     "t": 395.6466,
     "wave": 19,
     "preWave": false
    },
    {
     "type": "Upgrade",
     "towerName": "Poseidon (Lord)",
     "seqId": 12,
     "toLevel": 1,
     "t": 398.9485,
     "wave": 19,
     "preWave": false
    },
    {
     "type": "Upgrade",
     "towerName": "Poseidon (Lord)",
     "seqId": 12,
     "toLevel": 2,
     "t": 404.2933,
     "wave": 20,
     "preWave": false
    },
    {
     "type": "Upgrade",
     "towerName": "Poseidon (Lord)",
     "seqId": 12,
     "toLevel": 3,
     "t": 404.9165,
     "wave": 20,
     "preWave": false
    },
    {
     "type": "Place",
     "towerName": "Poseidon (Lord)",
     "seqId": 13,
     "x": 4.719184875488281,
     "y": 0.078,
     "z": -16.234878540039062,
     "t": 405.8728,
     "wave": 20,
     "preWave": false
    },
    {
     "type": "Upgrade",
     "towerName": "Poseidon (Lord)",
     "seqId": 13,
     "toLevel": 1,
     "t": 411.6126,
     "wave": 20,
     "preWave": false
    },
    {
     "type": "Upgrade",
     "towerName": "Poseidon (Lord)",
     "seqId": 13,
     "toLevel": 2,
     "t": 415.7706,
     "wave": 20,
     "preWave": false
    },
    {
     "type": "Upgrade",
     "towerName": "Poseidon (Lord)",
     "seqId": 13,
     "toLevel": 3,
     "t": 425.4218,
     "wave": 21,
     "preWave": false
    },
    {
     "type": "Place",
     "towerName": "Poseidon (Lord)",
     "seqId": 14,
     "x": 4.719184875488281,
     "y": 0.078,
     "z": -20.234878540039062,
     "t": 426.4424,
     "wave": 21,
     "preWave": false
    },
    {
     "type": "Upgrade",
     "towerName": "Poseidon (Lord)",
     "seqId": 14,
     "toLevel": 1,
     "t": 427.0748,
     "wave": 21,
     "preWave": false
    },
    {
     "type": "Upgrade",
     "towerName": "Poseidon (Lord)",
     "seqId": 14,
     "toLevel": 2,
     "t": 427.7052,
     "wave": 21,
     "preWave": false
    },
    {
     "type": "Upgrade",
     "towerName": "Poseidon (Lord)",
     "seqId": 14,
     "toLevel": 3,
     "t": 436.9961,
     "wave": 21,
     "preWave": false
    },
    {
     "type": "Place",
     "towerName": "Saint (Fallen)",
     "seqId": 15,
     "x": 0.21918487548828125,
     "y": 0.078,
     "z": -23.234878540039062,
     "t": 439.4455,
     "wave": 21,
     "preWave": false
    },
    {
     "type": "Upgrade",
     "towerName": "Saint (Fallen)",
     "seqId": 15,
     "toLevel": 1,
     "t": 446.6488,
     "wave": 22,
     "preWave": false
    },
    {
     "type": "Upgrade",
     "towerName": "Saint (Fallen)",
     "seqId": 15,
     "toLevel": 2,
     "t": 447.2554,
     "wave": 22,
     "preWave": false
    },
    {
     "type": "Upgrade",
     "towerName": "Saint (Fallen)",
     "seqId": 15,
     "toLevel": 3,
     "t": 447.8587,
     "wave": 22,
     "preWave": false
    },
    {
     "type": "Place",
     "towerName": "Saint (Fallen)",
     "seqId": 16,
     "x": -0.7808151245117188,
     "y": 0.078,
     "z": -26.234878540039062,
     "t": 448.8232,
     "wave": 22,
     "preWave": false
    },
    {
     "type": "Upgrade",
     "towerName": "Saint (Fallen)",
     "seqId": 16,
     "toLevel": 1,
     "t": 452.1086,
     "wave": 22,
     "preWave": false
    },
    {
     "type": "Upgrade",
     "towerName": "Saint (Fallen)",
     "seqId": 16,
     "toLevel": 2,
     "t": 458.3892,
     "wave": 22,
     "preWave": false
    },
    {
     "type": "Upgrade",
     "towerName": "Saint (Fallen)",
     "seqId": 16,
     "toLevel": 3,
     "t": 467.9332,
     "wave": 23,
     "preWave": false
    },
    {
     "type": "Upgrade",
     "towerName": "Dr. Omega",
     "seqId": 1,
     "toLevel": 4,
     "t": 468.4846,
     "wave": 23,
     "preWave": false
    },
    {
     "type": "Upgrade",
     "towerName": "Dr. Omega",
     "seqId": 1,
     "toLevel": 5,
     "t": 480.7411,
     "wave": 23,
     "preWave": false
    },
    {
     "type": "Upgrade",
     "towerName": "Dr. Omega",
     "seqId": 2,
     "toLevel": 4,
     "t": 489.165,
     "wave": 24,
     "preWave": false
    },
    {
     "type": "Upgrade",
     "towerName": "Dr. Omega",
     "seqId": 2,
     "toLevel": 5,
     "t": 494.5059,
     "wave": 24,
     "preWave": false
    },
    {
     "type": "Upgrade",
     "towerName": "Dr. Omega",
     "seqId": 3,
     "toLevel": 4,
     "t": 500.165,
     "wave": 24,
     "preWave": false
    },
    {
     "type": "Upgrade",
     "towerName": "Dr. Omega",
     "seqId": 3,
     "toLevel": 5,
     "t": 510.3891,
     "wave": 25,
     "preWave": false
    },
    {
     "type": "Upgrade",
     "towerName": "Galahad",
     "seqId": 7,
     "toLevel": 4,
     "t": 523.3083,
     "wave": 25,
     "preWave": false
    },
    {
     "type": "Upgrade",
     "towerName": "Galahad",
     "seqId": 7,
     "toLevel": 5,
     "t": 537.6818,
     "wave": 26,
     "preWave": false
    },
    {
     "type": "Upgrade",
     "towerName": "Galahad",
     "seqId": 8,
     "toLevel": 4,
     "t": 552.9481,
     "wave": 27,
     "preWave": false
    },
    {
     "type": "Upgrade",
     "towerName": "Galahad",
     "seqId": 8,
     "toLevel": 5,
     "t": 560.1447,
     "wave": 27,
     "preWave": false
    },
    {
     "type": "Upgrade",
     "towerName": "Galahad",
     "seqId": 9,
     "toLevel": 4,
     "t": 574.1964,
     "wave": 28,
     "preWave": false
    },
    {
     "type": "Upgrade",
     "towerName": "Galahad",
     "seqId": 9,
     "toLevel": 5,
     "t": 580.1864,
     "wave": 28,
     "preWave": false
    },
    {
     "type": "Upgrade",
     "towerName": "Galahad",
     "seqId": 10,
     "toLevel": 4,
     "t": 594.2689,
     "wave": 28,
     "preWave": false
    },
    {
     "type": "Upgrade",
     "towerName": "Galahad",
     "seqId": 10,
     "toLevel": 5,
     "t": 596.7198,
     "wave": 29,
     "preWave": false
    },
    {
     "type": "Upgrade",
     "towerName": "Poseidon (Lord)",
     "seqId": 11,
     "toLevel": 4,
     "t": 605.0794,
     "wave": 29,
     "preWave": false
    },
    {
     "type": "Upgrade",
     "towerName": "Poseidon (Lord)",
     "seqId": 11,
     "toLevel": 5,
     "t": 616.5319,
     "wave": 30,
     "preWave": false
    },
    {
     "type": "Upgrade",
     "towerName": "Poseidon (Lord)",
     "seqId": 12,
     "toLevel": 4,
     "t": 620.137,
     "wave": 30,
     "preWave": false
    },
    {
     "type": "Upgrade",
     "towerName": "Poseidon (Lord)",
     "seqId": 12,
     "toLevel": 5,
     "t": 630.9891,
     "wave": 30,
     "preWave": false
    },
    {
     "type": "Upgrade",
     "towerName": "Poseidon (Lord)",
     "seqId": 13,
     "toLevel": 4,
     "t": 637.8857,
     "wave": 31,
     "preWave": false
    },
    {
     "type": "Upgrade",
     "towerName": "Poseidon (Lord)",
     "seqId": 13,
     "toLevel": 5,
     "t": 638.5434,
     "wave": 31,
     "preWave": false
    },
    {
     "type": "Upgrade",
     "towerName": "Poseidon (Lord)",
     "seqId": 14,
     "toLevel": 4,
     "t": 647.5401,
     "wave": 31,
     "preWave": false
    },
    {
     "type": "Upgrade",
     "towerName": "Poseidon (Lord)",
     "seqId": 14,
     "toLevel": 5,
     "t": 657.6912,
     "wave": 31,
     "preWave": false
    },
    {
     "type": "Upgrade",
     "towerName": "Saint (Fallen)",
     "seqId": 15,
     "toLevel": 4,
     "t": 659.2217,
     "wave": 32,
     "preWave": false
    },
    {
     "type": "Upgrade",
     "towerName": "Saint (Fallen)",
     "seqId": 15,
     "toLevel": 5,
     "t": 661.3453,
     "wave": 32,
     "preWave": false
    },
    {
     "type": "Upgrade",
     "towerName": "Saint (Fallen)",
     "seqId": 16,
     "toLevel": 4,
     "t": 664.337,
     "wave": 32,
     "preWave": false
    },
    {
     "type": "Upgrade",
     "towerName": "Saint (Fallen)",
     "seqId": 16,
     "toLevel": 5,
     "t": 674.1771,
     "wave": 32,
     "preWave": false
    },
    {
     "type": "Upgrade",
     "towerName": "Poseidon (Lord)",
     "seqId": 11,
     "toLevel": 6,
     "t": 680.4996,
     "wave": 33,
     "preWave": false
    },
    {
     "type": "Upgrade",
     "towerName": "Poseidon (Lord)",
     "seqId": 12,
     "toLevel": 6,
     "t": 686.8233,
     "wave": 33,
     "preWave": false
    },
    {
     "type": "Upgrade",
     "towerName": "Poseidon (Lord)",
     "seqId": 13,
     "toLevel": 6,
     "t": 698.8192,
     "wave": 33,
     "preWave": false
    },
    {
     "type": "Upgrade",
     "towerName": "Poseidon (Lord)",
     "seqId": 14,
     "toLevel": 6,
     "t": 701.5242,
     "wave": 34,
     "preWave": false
    }
   ],
   "settings": {
    "autoSkipWave": true,
    "skipDelay": 0.5,
    "stopSkipAtWave": 48
   }
  }
 }
}

]==] },
	{ id = "RaidHard3_P2", playerSlot = 2, usernamePrefix = "V", revision = 1, json = [==[
{
 "settings": {
  "asapPlayback": true,
  "autoSkills": true,
  "autoSpeed": 2,
  "autoReady": true,
  "bossAutoSellEnabled": false,
  "selectedGameplay": "RaidHard3_P2",
  "autoMatchStage": false
 },
 "gameplays": {
  "RaidHard3_P2": {
   "map": "Raid",
   "difficulty": "Hard",
   "waves": 55,
   "label": "RaidHard3_P2",
   "baseTime": 1747.8333416771159,
   "recordedAt": 1797269861,
   "towers": {
    "Dr. Omega": 3,
    "Orvann": 3,
    "Dragon Slayer": 1,
    "Rose & Iron": 2,
    "Frost Princess": 3
   },
   "steps": [
    {
     "type": "Place",
     "towerName": "Dr. Omega",
     "seqId": 1,
     "x": -2.7808151245117188,
     "y": 0.078,
     "z": 0.7651214599609375,
     "t": 0.0,
     "wave": 0,
     "preWave": true
    },
    {
     "type": "Place",
     "towerName": "Dr. Omega",
     "seqId": 2,
     "x": 3.7191848754882812,
     "y": 0.078,
     "z": 1.7651214599609375,
     "t": 53.9469,
     "wave": 3,
     "preWave": false
    },
    {
     "type": "Upgrade",
     "towerName": "Dr. Omega",
     "seqId": 1,
     "toLevel": 1,
     "t": 85.7582,
     "wave": 5,
     "preWave": false
    },
    {
     "type": "Place",
     "towerName": "Dr. Omega",
     "seqId": 3,
     "x": -5.280815124511719,
     "y": 0.078,
     "z": -1.7348785400390625,
     "t": 98.2319,
     "wave": 5,
     "preWave": false
    },
    {
     "type": "Place",
     "towerName": "Orvann",
     "seqId": 4,
     "x": -27.28081512451172,
     "y": 0.077,
     "z": -11.234878540039062,
     "t": 99.8827,
     "wave": 5,
     "preWave": false
    },
    {
     "type": "Place",
     "towerName": "Orvann",
     "seqId": 5,
     "x": -28.78081512451172,
     "y": 0.078,
     "z": -16.234878540039062,
     "t": 107.2938,
     "wave": 6,
     "preWave": false
    },
    {
     "type": "Place",
     "towerName": "Orvann",
     "seqId": 6,
     "x": -26.28081512451172,
     "y": 0.078,
     "z": -14.234878540039062,
     "t": 108.3375,
     "wave": 6,
     "preWave": false
    },
    {
     "type": "Upgrade",
     "towerName": "Orvann",
     "seqId": 4,
     "toLevel": 1,
     "t": 111.9034,
     "wave": 6,
     "preWave": false
    },
    {
     "type": "Upgrade",
     "towerName": "Orvann",
     "seqId": 5,
     "toLevel": 1,
     "t": 119.0531,
     "wave": 6,
     "preWave": false
    },
    {
     "type": "Upgrade",
     "towerName": "Orvann",
     "seqId": 6,
     "toLevel": 1,
     "t": 128.0539,
     "wave": 7,
     "preWave": false
    },
    {
     "type": "Upgrade",
     "towerName": "Dr. Omega",
     "seqId": 2,
     "toLevel": 1,
     "t": 131.01,
     "wave": 7,
     "preWave": false
    },
    {
     "type": "Upgrade",
     "towerName": "Dr. Omega",
     "seqId": 3,
     "toLevel": 1,
     "t": 145.6614,
     "wave": 7,
     "preWave": false
    },
    {
     "type": "Upgrade",
     "towerName": "Orvann",
     "seqId": 4,
     "toLevel": 2,
     "t": 149.2798,
     "wave": 8,
     "preWave": false
    },
    {
     "type": "Upgrade",
     "towerName": "Orvann",
     "seqId": 5,
     "toLevel": 2,
     "t": 155.0182,
     "wave": 8,
     "preWave": false
    },
    {
     "type": "Upgrade",
     "towerName": "Orvann",
     "seqId": 6,
     "toLevel": 2,
     "t": 161.6365,
     "wave": 8,
     "preWave": false
    },
    {
     "type": "Upgrade",
     "towerName": "Dr. Omega",
     "seqId": 1,
     "toLevel": 2,
     "t": 170.6488,
     "wave": 9,
     "preWave": false
    },
    {
     "type": "Upgrade",
     "towerName": "Dr. Omega",
     "seqId": 1,
     "toLevel": 3,
     "t": 191.9099,
     "wave": 10,
     "preWave": false
    },
    {
     "type": "Upgrade",
     "towerName": "Orvann",
     "seqId": 4,
     "toLevel": 3,
     "t": 192.516,
     "wave": 10,
     "preWave": false
    },
    {
     "type": "Upgrade",
     "towerName": "Orvann",
     "seqId": 5,
     "toLevel": 3,
     "t": 202.7332,
     "wave": 10,
     "preWave": false
    },
    {
     "type": "Upgrade",
     "towerName": "Orvann",
     "seqId": 6,
     "toLevel": 3,
     "t": 212.919,
     "wave": 11,
     "preWave": false
    },
    {
     "type": "Place",
     "towerName": "Dragon Slayer",
     "seqId": 7,
     "x": -9.780815124511719,
     "y": 0.078,
     "z": -15.234878540039062,
     "t": 221.5287,
     "wave": 11,
     "preWave": false
    },
    {
     "type": "Upgrade",
     "towerName": "Dragon Slayer",
     "seqId": 7,
     "toLevel": 1,
     "t": 234.4249,
     "wave": 12,
     "preWave": false
    },
    {
     "type": "Upgrade",
     "towerName": "Dragon Slayer",
     "seqId": 7,
     "toLevel": 2,
     "t": 255.3928,
     "wave": 13,
     "preWave": false
    },
    {
     "type": "Upgrade",
     "towerName": "Orvann",
     "seqId": 4,
     "toLevel": 4,
     "t": 261.0911,
     "wave": 13,
     "preWave": false
    },
    {
     "type": "Upgrade",
     "towerName": "Orvann",
     "seqId": 5,
     "toLevel": 4,
     "t": 276.7271,
     "wave": 14,
     "preWave": false
    },
    {
     "type": "Upgrade",
     "towerName": "Orvann",
     "seqId": 6,
     "toLevel": 4,
     "t": 277.3839,
     "wave": 14,
     "preWave": false
    },
    {
     "type": "Upgrade",
     "towerName": "Orvann",
     "seqId": 4,
     "toLevel": 5,
     "t": 298.0559,
     "wave": 15,
     "preWave": false
    },
    {
     "type": "Upgrade",
     "towerName": "Orvann",
     "seqId": 5,
     "toLevel": 5,
     "t": 304.3434,
     "wave": 15,
     "preWave": false
    },
    {
     "type": "Upgrade",
     "towerName": "Orvann",
     "seqId": 6,
     "toLevel": 5,
     "t": 319.3655,
     "wave": 16,
     "preWave": false
    },
    {
     "type": "Upgrade",
     "towerName": "Dr. Omega",
     "seqId": 2,
     "toLevel": 2,
     "t": 319.9632,
     "wave": 16,
     "preWave": false
    },
    {
     "type": "Upgrade",
     "towerName": "Dr. Omega",
     "seqId": 2,
     "toLevel": 3,
     "t": 320.5664,
     "wave": 16,
     "preWave": false
    },
    {
     "type": "Upgrade",
     "towerName": "Dr. Omega",
     "seqId": 3,
     "toLevel": 2,
     "t": 325.7163,
     "wave": 16,
     "preWave": false
    },
    {
     "type": "Upgrade",
     "towerName": "Dr. Omega",
     "seqId": 3,
     "toLevel": 3,
     "t": 340.4271,
     "wave": 17,
     "preWave": false
    },
    {
     "type": "Place",
     "towerName": "Rose & Iron",
     "seqId": 8,
     "x": -1.7808151245117188,
     "y": 0.078,
     "z": -14.234878540039062,
     "t": 341.2739,
     "wave": 17,
     "preWave": false
    },
    {
     "type": "Upgrade",
     "towerName": "Rose & Iron",
     "seqId": 8,
     "toLevel": 1,
     "t": 341.8329,
     "wave": 17,
     "preWave": false
    },
    {
     "type": "Upgrade",
     "towerName": "Rose & Iron",
     "seqId": 8,
     "toLevel": 2,
     "t": 342.4845,
     "wave": 17,
     "preWave": false
    },
    {
     "type": "Upgrade",
     "towerName": "Rose & Iron",
     "seqId": 8,
     "toLevel": 3,
     "t": 343.0927,
     "wave": 17,
     "preWave": false
    },
    {
     "type": "Place",
     "towerName": "Rose & Iron",
     "seqId": 9,
     "x": -2.7808151245117188,
     "y": 0.078,
     "z": -11.234878540039062,
     "t": 343.9409,
     "wave": 17,
     "preWave": false
    },
    {
     "type": "Upgrade",
     "towerName": "Rose & Iron",
     "seqId": 9,
     "toLevel": 1,
     "t": 344.5764,
     "wave": 17,
     "preWave": false
    },
    {
     "type": "Upgrade",
     "towerName": "Rose & Iron",
     "seqId": 9,
     "toLevel": 2,
     "t": 347.0219,
     "wave": 17,
     "preWave": false
    },
    {
     "type": "Upgrade",
     "towerName": "Rose & Iron",
     "seqId": 9,
     "toLevel": 3,
     "t": 361.6644,
     "wave": 18,
     "preWave": false
    },
    {
     "type": "Place",
     "towerName": "Frost Princess",
     "seqId": 10,
     "x": -5.280815124511719,
     "y": 0.078,
     "z": -14.234878540039062,
     "t": 362.6601,
     "wave": 18,
     "preWave": false
    },
    {
     "type": "Upgrade",
     "towerName": "Frost Princess",
     "seqId": 10,
     "toLevel": 1,
     "t": 363.306,
     "wave": 18,
     "preWave": false
    },
    {
     "type": "Upgrade",
     "towerName": "Frost Princess",
     "seqId": 10,
     "toLevel": 2,
     "t": 363.9442,
     "wave": 18,
     "preWave": false
    },
    {
     "type": "Upgrade",
     "towerName": "Frost Princess",
     "seqId": 10,
     "toLevel": 3,
     "t": 364.5149,
     "wave": 18,
     "preWave": false
    },
    {
     "type": "Place",
     "towerName": "Frost Princess",
     "seqId": 11,
     "x": 0.7191848754882812,
     "y": 0.078,
     "z": -11.734878540039062,
     "t": 365.2778,
     "wave": 18,
     "preWave": false
    },
    {
     "type": "Upgrade",
     "towerName": "Frost Princess",
     "seqId": 11,
     "toLevel": 1,
     "t": 371.2458,
     "wave": 18,
     "preWave": false
    },
    {
     "type": "Upgrade",
     "towerName": "Frost Princess",
     "seqId": 11,
     "toLevel": 2,
     "t": 374.7868,
     "wave": 18,
     "preWave": false
    },
    {
     "type": "Upgrade",
     "towerName": "Frost Princess",
     "seqId": 11,
     "toLevel": 3,
     "t": 382.8825,
     "wave": 19,
     "preWave": false
    },
    {
     "type": "Place",
     "towerName": "Frost Princess",
     "seqId": 12,
     "x": -6.280815124511719,
     "y": 0.078,
     "z": -11.234878540039062,
     "t": 383.662,
     "wave": 19,
     "preWave": false
    },
    {
     "type": "Upgrade",
     "towerName": "Frost Princess",
     "seqId": 12,
     "toLevel": 1,
     "t": 384.2777,
     "wave": 19,
     "preWave": false
    },
    {
     "type": "Upgrade",
     "towerName": "Frost Princess",
     "seqId": 12,
     "toLevel": 2,
     "t": 384.889,
     "wave": 19,
     "preWave": false
    },
    {
     "type": "Upgrade",
     "towerName": "Frost Princess",
     "seqId": 12,
     "toLevel": 3,
     "t": 389.7473,
     "wave": 19,
     "preWave": false
    },
    {
     "type": "Upgrade",
     "towerName": "Dragon Slayer",
     "seqId": 7,
     "toLevel": 3,
     "t": 404.1567,
     "wave": 20,
     "preWave": false
    },
    {
     "type": "Upgrade",
     "towerName": "Dr. Omega",
     "seqId": 1,
     "toLevel": 4,
     "t": 404.7591,
     "wave": 20,
     "preWave": false
    },
    {
     "type": "Upgrade",
     "towerName": "Dr. Omega",
     "seqId": 1,
     "toLevel": 5,
     "t": 417.3711,
     "wave": 20,
     "preWave": false
    },
    {
     "type": "Upgrade",
     "towerName": "Dr. Omega",
     "seqId": 2,
     "toLevel": 4,
     "t": 425.4708,
     "wave": 21,
     "preWave": false
    },
    {
     "type": "Upgrade",
     "towerName": "Dr. Omega",
     "seqId": 2,
     "toLevel": 5,
     "t": 432.4094,
     "wave": 21,
     "preWave": false
    },
    {
     "type": "Upgrade",
     "towerName": "Dr. Omega",
     "seqId": 3,
     "toLevel": 4,
     "t": 439.909,
     "wave": 21,
     "preWave": false
    },
    {
     "type": "Upgrade",
     "towerName": "Dr. Omega",
     "seqId": 3,
     "toLevel": 5,
     "t": 446.7637,
     "wave": 22,
     "preWave": false
    },
    {
     "type": "Upgrade",
     "towerName": "Rose & Iron",
     "seqId": 8,
     "toLevel": 4,
     "t": 452.1891,
     "wave": 22,
     "preWave": false
    },
    {
     "type": "Upgrade",
     "towerName": "Rose & Iron",
     "seqId": 8,
     "toLevel": 5,
     "t": 467.7852,
     "wave": 23,
     "preWave": false
    },
    {
     "type": "Upgrade",
     "towerName": "Rose & Iron",
     "seqId": 9,
     "toLevel": 4,
     "t": 468.3945,
     "wave": 23,
     "preWave": false
    },
    {
     "type": "Upgrade",
     "towerName": "Rose & Iron",
     "seqId": 9,
     "toLevel": 5,
     "t": 487.0366,
     "wave": 23,
     "preWave": false
    },
    {
     "type": "Upgrade",
     "towerName": "Frost Princess",
     "seqId": 10,
     "toLevel": 4,
     "t": 489.1799,
     "wave": 24,
     "preWave": false
    },
    {
     "type": "Upgrade",
     "towerName": "Frost Princess",
     "seqId": 10,
     "toLevel": 5,
     "t": 500.6254,
     "wave": 24,
     "preWave": false
    },
    {
     "type": "Upgrade",
     "towerName": "Frost Princess",
     "seqId": 11,
     "toLevel": 4,
     "t": 510.5038,
     "wave": 25,
     "preWave": false
    },
    {
     "type": "Upgrade",
     "towerName": "Frost Princess",
     "seqId": 11,
     "toLevel": 5,
     "t": 521.657,
     "wave": 25,
     "preWave": false
    },
    {
     "type": "Upgrade",
     "towerName": "Frost Princess",
     "seqId": 12,
     "toLevel": 4,
     "t": 531.6019,
     "wave": 26,
     "preWave": false
    },
    {
     "type": "Upgrade",
     "towerName": "Frost Princess",
     "seqId": 12,
     "toLevel": 5,
     "t": 537.8802,
     "wave": 26,
     "preWave": false
    },
    {
     "type": "Upgrade",
     "towerName": "Dragon Slayer",
     "seqId": 7,
     "toLevel": 4,
     "t": 552.9058,
     "wave": 27,
     "preWave": false
    },
    {
     "type": "Upgrade",
     "towerName": "Dragon Slayer",
     "seqId": 7,
     "toLevel": 5,
     "t": 574.1777,
     "wave": 28,
     "preWave": false
    },
    {
     "type": "Upgrade",
     "towerName": "Rose & Iron",
     "seqId": 8,
     "toLevel": 6,
     "t": 580.53,
     "wave": 28,
     "preWave": false
    },
    {
     "type": "Upgrade",
     "towerName": "Rose & Iron",
     "seqId": 9,
     "toLevel": 6,
     "t": 595.1887,
     "wave": 29,
     "preWave": false
    },
    {
     "type": "Upgrade",
     "towerName": "Frost Princess",
     "seqId": 10,
     "toLevel": 6,
     "t": 601.738,
     "wave": 29,
     "preWave": false
    },
    {
     "type": "Upgrade",
     "towerName": "Frost Princess",
     "seqId": 10,
     "toLevel": 7,
     "t": 616.7811,
     "wave": 30,
     "preWave": false
    },
    {
     "type": "Upgrade",
     "towerName": "Frost Princess",
     "seqId": 11,
     "toLevel": 6,
     "t": 636.3154,
     "wave": 30,
     "preWave": false
    },
    {
     "type": "Upgrade",
     "towerName": "Frost Princess",
     "seqId": 11,
     "toLevel": 7,
     "t": 640.4763,
     "wave": 31,
     "preWave": false
    },
    {
     "type": "Upgrade",
     "towerName": "Frost Princess",
     "seqId": 12,
     "toLevel": 6,
     "t": 659.112,
     "wave": 32,
     "preWave": false
    },
    {
     "type": "Upgrade",
     "towerName": "Frost Princess",
     "seqId": 12,
     "toLevel": 7,
     "t": 662.059,
     "wave": 32,
     "preWave": false
    },
    {
     "type": "Upgrade",
     "towerName": "Dragon Slayer",
     "seqId": 7,
     "toLevel": 6,
     "t": 680.3511,
     "wave": 33,
     "preWave": false
    },
    {
     "type": "Upgrade",
     "towerName": "Dragon Slayer",
     "seqId": 7,
     "toLevel": 7,
     "t": 704.993,
     "wave": 34,
     "preWave": false
    }
   ],
   "settings": {
    "autoSkipWave": true,
    "skipDelay": 0.5,
    "stopSkipAtWave": 48
   }
  }
 }
}

]==] },
	{ id = "RaidHard3_P3", playerSlot = 3, usernamePrefix = "S", revision = 1, json = [==[
{
 "settings": {
  "asapPlayback": true,
  "autoSkills": true,
  "autoSpeed": 2,
  "autoReady": true,
  "bossAutoSellEnabled": false,
  "selectedGameplay": "RaidHard3_P3",
  "autoMatchStage": false
 },
 "gameplays": {
  "RaidHard3_P3": {
   "map": "Raid",
   "difficulty": "Hard",
   "waves": 55,
   "label": "RaidHard3_P3",
   "baseTime": 1747.8333416771159,
   "recordedAt": 1797269861,
   "towers": {
    "Elder Wizard": 3,
    "Orvann": 3,
    "Kitsune Samurai": 4,
    "Galahad": 4,
    "Poseidon": 5
   },
   "steps": [
    {
     "type": "Place",
     "towerName": "Elder Wizard",
     "seqId": 4,
     "x": -0.7808151245117188,
     "y": 0.078,
     "z": -8.734878540039062,
     "t": 0.0,
     "wave": 0,
     "preWave": true
    },
    {
     "type": "Upgrade",
     "towerName": "Elder Wizard",
     "seqId": 4,
     "toLevel": 1,
     "t": 56.4289,
     "wave": 3,
     "preWave": false
    },
    {
     "type": "Upgrade",
     "towerName": "Elder Wizard",
     "seqId": 4,
     "toLevel": 2,
     "t": 99.6703,
     "wave": 5,
     "preWave": false
    },
    {
     "type": "Place",
     "towerName": "Orvann",
     "seqId": 1,
     "x": -33.78081512451172,
     "y": 0.077,
     "z": -11.234878540039062,
     "t": 107.0328,
     "wave": 6,
     "preWave": false
    },
    {
     "type": "Place",
     "towerName": "Orvann",
     "seqId": 2,
     "x": -31.78081512451172,
     "y": 0.078,
     "z": -17.234878540039062,
     "t": 108.259,
     "wave": 6,
     "preWave": false
    },
    {
     "type": "Place",
     "towerName": "Orvann",
     "seqId": 3,
     "x": -28.28081512451172,
     "y": 0.077,
     "z": -8.234878540039062,
     "t": 112.2164,
     "wave": 6,
     "preWave": false
    },
    {
     "type": "Upgrade",
     "towerName": "Orvann",
     "seqId": 1,
     "toLevel": 1,
     "t": 119.1374,
     "wave": 6,
     "preWave": false
    },
    {
     "type": "Upgrade",
     "towerName": "Orvann",
     "seqId": 2,
     "toLevel": 1,
     "t": 128.1159,
     "wave": 7,
     "preWave": false
    },
    {
     "type": "Upgrade",
     "towerName": "Orvann",
     "seqId": 3,
     "toLevel": 1,
     "t": 128.7007,
     "wave": 7,
     "preWave": false
    },
    {
     "type": "Upgrade",
     "towerName": "Orvann",
     "seqId": 1,
     "toLevel": 2,
     "t": 133.4873,
     "wave": 7,
     "preWave": false
    },
    {
     "type": "Upgrade",
     "towerName": "Orvann",
     "seqId": 2,
     "toLevel": 2,
     "t": 144.5761,
     "wave": 7,
     "preWave": false
    },
    {
     "type": "Upgrade",
     "towerName": "Orvann",
     "seqId": 3,
     "toLevel": 2,
     "t": 149.4194,
     "wave": 8,
     "preWave": false
    },
    {
     "type": "Upgrade",
     "towerName": "Orvann",
     "seqId": 1,
     "toLevel": 3,
     "t": 158.3627,
     "wave": 8,
     "preWave": false
    },
    {
     "type": "Upgrade",
     "towerName": "Orvann",
     "seqId": 2,
     "toLevel": 3,
     "t": 170.6669,
     "wave": 9,
     "preWave": false
    },
    {
     "type": "Upgrade",
     "towerName": "Orvann",
     "seqId": 3,
     "toLevel": 3,
     "t": 171.3192,
     "wave": 9,
     "preWave": false
    },
    {
     "type": "Upgrade",
     "towerName": "Orvann",
     "seqId": 1,
     "toLevel": 4,
     "t": 191.6763,
     "wave": 10,
     "preWave": false
    },
    {
     "type": "Upgrade",
     "towerName": "Orvann",
     "seqId": 2,
     "toLevel": 4,
     "t": 192.2918,
     "wave": 10,
     "preWave": false
    },
    {
     "type": "Upgrade",
     "towerName": "Orvann",
     "seqId": 3,
     "toLevel": 4,
     "t": 213.001,
     "wave": 11,
     "preWave": false
    },
    {
     "type": "Upgrade",
     "towerName": "Orvann",
     "seqId": 1,
     "toLevel": 5,
     "t": 219.0301,
     "wave": 11,
     "preWave": false
    },
    {
     "type": "Upgrade",
     "towerName": "Orvann",
     "seqId": 2,
     "toLevel": 5,
     "t": 234.3585,
     "wave": 12,
     "preWave": false
    },
    {
     "type": "Upgrade",
     "towerName": "Orvann",
     "seqId": 3,
     "toLevel": 5,
     "t": 244.5735,
     "wave": 12,
     "preWave": false
    },
    {
     "type": "Upgrade",
     "towerName": "Elder Wizard",
     "seqId": 4,
     "toLevel": 3,
     "t": 255.6764,
     "wave": 13,
     "preWave": false
    },
    {
     "type": "Place",
     "towerName": "Elder Wizard",
     "seqId": 5,
     "x": 3.7191848754882812,
     "y": 0.078,
     "z": -13.234878540039062,
     "t": 256.7941,
     "wave": 13,
     "preWave": false
    },
    {
     "type": "Upgrade",
     "towerName": "Elder Wizard",
     "seqId": 5,
     "toLevel": 1,
     "t": 257.4535,
     "wave": 13,
     "preWave": false
    },
    {
     "type": "Upgrade",
     "towerName": "Elder Wizard",
     "seqId": 5,
     "toLevel": 2,
     "t": 258.0652,
     "wave": 13,
     "preWave": false
    },
    {
     "type": "Upgrade",
     "towerName": "Elder Wizard",
     "seqId": 5,
     "toLevel": 3,
     "t": 258.6991,
     "wave": 13,
     "preWave": false
    },
    {
     "type": "Place",
     "towerName": "Elder Wizard",
     "seqId": 6,
     "x": -4.280815124511719,
     "y": 0.078,
     "z": -8.234878540039062,
     "t": 259.924,
     "wave": 13,
     "preWave": false
    },
    {
     "type": "Upgrade",
     "towerName": "Elder Wizard",
     "seqId": 6,
     "toLevel": 1,
     "t": 260.5434,
     "wave": 13,
     "preWave": false
    },
    {
     "type": "Upgrade",
     "towerName": "Elder Wizard",
     "seqId": 6,
     "toLevel": 2,
     "t": 261.1181,
     "wave": 13,
     "preWave": false
    },
    {
     "type": "Upgrade",
     "towerName": "Elder Wizard",
     "seqId": 6,
     "toLevel": 3,
     "t": 270.983,
     "wave": 13,
     "preWave": false
    },
    {
     "type": "Place",
     "towerName": "Kitsune Samurai",
     "seqId": 7,
     "x": 2.7191848754882812,
     "y": 0.078,
     "z": -9.234878540039062,
     "t": 276.8735,
     "wave": 14,
     "preWave": false
    },
    {
     "type": "Upgrade",
     "towerName": "Kitsune Samurai",
     "seqId": 7,
     "toLevel": 1,
     "t": 277.533,
     "wave": 14,
     "preWave": false
    },
    {
     "type": "Upgrade",
     "towerName": "Kitsune Samurai",
     "seqId": 7,
     "toLevel": 2,
     "t": 278.1045,
     "wave": 14,
     "preWave": false
    },
    {
     "type": "Upgrade",
     "towerName": "Kitsune Samurai",
     "seqId": 7,
     "toLevel": 3,
     "t": 297.8582,
     "wave": 15,
     "preWave": false
    },
    {
     "type": "Place",
     "towerName": "Kitsune Samurai",
     "seqId": 8,
     "x": -9.780815124511719,
     "y": 0.078,
     "z": -11.734878540039062,
     "t": 298.7462,
     "wave": 15,
     "preWave": false
    },
    {
     "type": "Upgrade",
     "towerName": "Kitsune Samurai",
     "seqId": 8,
     "toLevel": 1,
     "t": 299.288,
     "wave": 15,
     "preWave": false
    },
    {
     "type": "Upgrade",
     "towerName": "Kitsune Samurai",
     "seqId": 8,
     "toLevel": 2,
     "t": 299.8395,
     "wave": 15,
     "preWave": false
    },
    {
     "type": "Upgrade",
     "towerName": "Kitsune Samurai",
     "seqId": 8,
     "toLevel": 3,
     "t": 319.3483,
     "wave": 16,
     "preWave": false
    },
    {
     "type": "Place",
     "towerName": "Kitsune Samurai",
     "seqId": 9,
     "x": -7.780815124511719,
     "y": 0.078,
     "z": -8.234878540039062,
     "t": 320.118,
     "wave": 16,
     "preWave": false
    },
    {
     "type": "Upgrade",
     "towerName": "Kitsune Samurai",
     "seqId": 9,
     "toLevel": 1,
     "t": 320.6716,
     "wave": 16,
     "preWave": false
    },
    {
     "type": "Upgrade",
     "towerName": "Kitsune Samurai",
     "seqId": 9,
     "toLevel": 2,
     "t": 336.2634,
     "wave": 16,
     "preWave": false
    },
    {
     "type": "Upgrade",
     "towerName": "Kitsune Samurai",
     "seqId": 9,
     "toLevel": 3,
     "t": 340.5047,
     "wave": 17,
     "preWave": false
    },
    {
     "type": "Place",
     "towerName": "Kitsune Samurai",
     "seqId": 10,
     "x": -1.7808151245117188,
     "y": 0.078,
     "z": -5.7348785400390625,
     "t": 341.703,
     "wave": 17,
     "preWave": false
    },
    {
     "type": "Upgrade",
     "towerName": "Kitsune Samurai",
     "seqId": 10,
     "toLevel": 1,
     "t": 350.6645,
     "wave": 17,
     "preWave": false
    },
    {
     "type": "Upgrade",
     "towerName": "Kitsune Samurai",
     "seqId": 10,
     "toLevel": 2,
     "t": 361.7169,
     "wave": 18,
     "preWave": false
    },
    {
     "type": "Upgrade",
     "towerName": "Kitsune Samurai",
     "seqId": 10,
     "toLevel": 3,
     "t": 371.3256,
     "wave": 18,
     "preWave": false
    },
    {
     "type": "Place",
     "towerName": "Galahad",
     "seqId": 11,
     "x": -12.280815124511719,
     "y": 0.078,
     "z": -17.734878540039062,
     "t": 372.9829,
     "wave": 18,
     "preWave": false
    },
    {
     "type": "Upgrade",
     "towerName": "Galahad",
     "seqId": 11,
     "toLevel": 1,
     "t": 379.0348,
     "wave": 18,
     "preWave": false
    },
    {
     "type": "Upgrade",
     "towerName": "Galahad",
     "seqId": 11,
     "toLevel": 2,
     "t": 382.9828,
     "wave": 19,
     "preWave": false
    },
    {
     "type": "Upgrade",
     "towerName": "Galahad",
     "seqId": 11,
     "toLevel": 3,
     "t": 383.6363,
     "wave": 19,
     "preWave": false
    },
    {
     "type": "Place",
     "towerName": "Galahad",
     "seqId": 12,
     "x": -12.780815124511719,
     "y": 0.078,
     "z": -22.234878540039062,
     "t": 384.8433,
     "wave": 19,
     "preWave": false
    },
    {
     "type": "Upgrade",
     "towerName": "Galahad",
     "seqId": 12,
     "toLevel": 1,
     "t": 393.8629,
     "wave": 19,
     "preWave": false
    },
    {
     "type": "Upgrade",
     "towerName": "Galahad",
     "seqId": 12,
     "toLevel": 2,
     "t": 404.0073,
     "wave": 20,
     "preWave": false
    },
    {
     "type": "Upgrade",
     "towerName": "Galahad",
     "seqId": 12,
     "toLevel": 3,
     "t": 404.6034,
     "wave": 20,
     "preWave": false
    },
    {
     "type": "Place",
     "towerName": "Galahad",
     "seqId": 13,
     "x": -14.780815124511719,
     "y": 0.078,
     "z": -19.734878540039062,
     "t": 405.8023,
     "wave": 20,
     "preWave": false
    },
    {
     "type": "Upgrade",
     "towerName": "Galahad",
     "seqId": 13,
     "toLevel": 1,
     "t": 406.373,
     "wave": 20,
     "preWave": false
    },
    {
     "type": "Upgrade",
     "towerName": "Galahad",
     "seqId": 13,
     "toLevel": 2,
     "t": 415.3947,
     "wave": 20,
     "preWave": false
    },
    {
     "type": "Upgrade",
     "towerName": "Galahad",
     "seqId": 13,
     "toLevel": 3,
     "t": 425.5949,
     "wave": 21,
     "preWave": false
    },
    {
     "type": "Place",
     "towerName": "Galahad",
     "seqId": 14,
     "x": -12.780815124511719,
     "y": 0.078,
     "z": -14.234878540039062,
     "t": 426.4047,
     "wave": 21,
     "preWave": false
    },
    {
     "type": "Upgrade",
     "towerName": "Galahad",
     "seqId": 14,
     "toLevel": 1,
     "t": 427.0401,
     "wave": 21,
     "preWave": false
    },
    {
     "type": "Upgrade",
     "towerName": "Galahad",
     "seqId": 14,
     "toLevel": 2,
     "t": 427.5987,
     "wave": 21,
     "preWave": false
    },
    {
     "type": "Upgrade",
     "towerName": "Galahad",
     "seqId": 14,
     "toLevel": 3,
     "t": 439.6036,
     "wave": 21,
     "preWave": false
    },
    {
     "type": "Place",
     "towerName": "Poseidon",
     "seqId": 15,
     "x": 5.719184875488281,
     "y": 0.078,
     "z": -10.734878540039062,
     "t": 441.3426,
     "wave": 21,
     "preWave": false
    },
    {
     "type": "Upgrade",
     "towerName": "Poseidon",
     "seqId": 15,
     "toLevel": 1,
     "t": 446.7156,
     "wave": 22,
     "preWave": false
    },
    {
     "type": "Upgrade",
     "towerName": "Poseidon",
     "seqId": 15,
     "toLevel": 2,
     "t": 447.2759,
     "wave": 22,
     "preWave": false
    },
    {
     "type": "Upgrade",
     "towerName": "Poseidon",
     "seqId": 15,
     "toLevel": 3,
     "t": 447.9052,
     "wave": 22,
     "preWave": false
    },
    {
     "type": "Place",
     "towerName": "Poseidon",
     "seqId": 16,
     "x": 1.7191848754882812,
     "y": 0.078,
     "z": -6.2348785400390625,
     "t": 449.1277,
     "wave": 22,
     "preWave": false
    },
    {
     "type": "Upgrade",
     "towerName": "Poseidon",
     "seqId": 16,
     "toLevel": 1,
     "t": 449.7545,
     "wave": 22,
     "preWave": false
    },
    {
     "type": "Upgrade",
     "towerName": "Poseidon",
     "seqId": 16,
     "toLevel": 2,
     "t": 450.311,
     "wave": 22,
     "preWave": false
    },
    {
     "type": "Upgrade",
     "towerName": "Poseidon",
     "seqId": 16,
     "toLevel": 3,
     "t": 456.8789,
     "wave": 22,
     "preWave": false
    },
    {
     "type": "Place",
     "towerName": "Poseidon",
     "seqId": 17,
     "x": 7.219184875488281,
     "y": 0.078,
     "z": -14.234878540039062,
     "t": 458.6103,
     "wave": 22,
     "preWave": false
    },
    {
     "type": "Upgrade",
     "towerName": "Poseidon",
     "seqId": 17,
     "toLevel": 1,
     "t": 459.177,
     "wave": 22,
     "preWave": false
    },
    {
     "type": "Upgrade",
     "towerName": "Poseidon",
     "seqId": 17,
     "toLevel": 2,
     "t": 460.3622,
     "wave": 22,
     "preWave": false
    },
    {
     "type": "Upgrade",
     "towerName": "Poseidon",
     "seqId": 17,
     "toLevel": 3,
     "t": 467.8606,
     "wave": 23,
     "preWave": false
    },
    {
     "type": "Place",
     "towerName": "Poseidon",
     "seqId": 18,
     "x": -5.280815124511719,
     "y": 0.078,
     "z": -5.2348785400390625,
     "t": 469.0226,
     "wave": 23,
     "preWave": false
    },
    {
     "type": "Upgrade",
     "towerName": "Poseidon",
     "seqId": 18,
     "toLevel": 1,
     "t": 469.5821,
     "wave": 23,
     "preWave": false
    },
    {
     "type": "Upgrade",
     "towerName": "Poseidon",
     "seqId": 18,
     "toLevel": 2,
     "t": 470.204,
     "wave": 23,
     "preWave": false
    },
    {
     "type": "Upgrade",
     "towerName": "Poseidon",
     "seqId": 18,
     "toLevel": 3,
     "t": 471.7567,
     "wave": 23,
     "preWave": false
    },
    {
     "type": "Place",
     "towerName": "Poseidon",
     "seqId": 19,
     "x": 7.219184875488281,
     "y": 0.078,
     "z": -18.234878540039062,
     "t": 474.1907,
     "wave": 23,
     "preWave": false
    },
    {
     "type": "Upgrade",
     "towerName": "Poseidon",
     "seqId": 19,
     "toLevel": 1,
     "t": 475.7336,
     "wave": 23,
     "preWave": false
    },
    {
     "type": "Upgrade",
     "towerName": "Poseidon",
     "seqId": 19,
     "toLevel": 2,
     "t": 479.3449,
     "wave": 23,
     "preWave": false
    },
    {
     "type": "Upgrade",
     "towerName": "Poseidon",
     "seqId": 19,
     "toLevel": 3,
     "t": 489.2627,
     "wave": 24,
     "preWave": false
    },
    {
     "type": "Upgrade",
     "towerName": "Elder Wizard",
     "seqId": 4,
     "toLevel": 4,
     "t": 489.813,
     "wave": 24,
     "preWave": false
    },
    {
     "type": "Upgrade",
     "towerName": "Elder Wizard",
     "seqId": 4,
     "toLevel": 5,
     "t": 494.0079,
     "wave": 24,
     "preWave": false
    },
    {
     "type": "Upgrade",
     "towerName": "Elder Wizard",
     "seqId": 5,
     "toLevel": 4,
     "t": 497.308,
     "wave": 24,
     "preWave": false
    },
    {
     "type": "Upgrade",
     "towerName": "Elder Wizard",
     "seqId": 5,
     "toLevel": 5,
     "t": 510.4897,
     "wave": 25,
     "preWave": false
    },
    {
     "type": "Upgrade",
     "towerName": "Elder Wizard",
     "seqId": 6,
     "toLevel": 4,
     "t": 511.0621,
     "wave": 25,
     "preWave": false
    },
    {
     "type": "Upgrade",
     "towerName": "Elder Wizard",
     "seqId": 6,
     "toLevel": 5,
     "t": 511.6087,
     "wave": 25,
     "preWave": false
    },
    {
     "type": "Upgrade",
     "towerName": "Kitsune Samurai",
     "seqId": 7,
     "toLevel": 4,
     "t": 531.6974,
     "wave": 26,
     "preWave": false
    },
    {
     "type": "Upgrade",
     "towerName": "Kitsune Samurai",
     "seqId": 7,
     "toLevel": 5,
     "t": 553.0467,
     "wave": 27,
     "preWave": false
    },
    {
     "type": "Upgrade",
     "towerName": "Kitsune Samurai",
     "seqId": 8,
     "toLevel": 4,
     "t": 560.2244,
     "wave": 27,
     "preWave": false
    },
    {
     "type": "Upgrade",
     "towerName": "Kitsune Samurai",
     "seqId": 8,
     "toLevel": 5,
     "t": 574.0366,
     "wave": 28,
     "preWave": false
    },
    {
     "type": "Upgrade",
     "towerName": "Kitsune Samurai",
     "seqId": 9,
     "toLevel": 4,
     "t": 588.4161,
     "wave": 28,
     "preWave": false
    },
    {
     "type": "Upgrade",
     "towerName": "Kitsune Samurai",
     "seqId": 9,
     "toLevel": 5,
     "t": 599.2521,
     "wave": 29,
     "preWave": false
    },
    {
     "type": "Upgrade",
     "towerName": "Kitsune Samurai",
     "seqId": 10,
     "toLevel": 4,
     "t": 616.3082,
     "wave": 30,
     "preWave": false
    },
    {
     "type": "Upgrade",
     "towerName": "Kitsune Samurai",
     "seqId": 10,
     "toLevel": 5,
     "t": 626.4483,
     "wave": 30,
     "preWave": false
    },
    {
     "type": "Upgrade",
     "towerName": "Galahad",
     "seqId": 11,
     "toLevel": 4,
     "t": 636.0925,
     "wave": 30,
     "preWave": false
    },
    {
     "type": "Upgrade",
     "towerName": "Galahad",
     "seqId": 11,
     "toLevel": 5,
     "t": 637.8925,
     "wave": 31,
     "preWave": false
    },
    {
     "type": "Upgrade",
     "towerName": "Galahad",
     "seqId": 12,
     "toLevel": 4,
     "t": 648.7084,
     "wave": 31,
     "preWave": false
    },
    {
     "type": "Upgrade",
     "towerName": "Galahad",
     "seqId": 12,
     "toLevel": 5,
     "t": 659.1611,
     "wave": 32,
     "preWave": false
    },
    {
     "type": "Upgrade",
     "towerName": "Galahad",
     "seqId": 13,
     "toLevel": 4,
     "t": 660.0179,
     "wave": 32,
     "preWave": false
    },
    {
     "type": "Upgrade",
     "towerName": "Galahad",
     "seqId": 13,
     "toLevel": 5,
     "t": 664.8631,
     "wave": 32,
     "preWave": false
    },
    {
     "type": "Upgrade",
     "towerName": "Galahad",
     "seqId": 14,
     "toLevel": 4,
     "t": 676.5343,
     "wave": 32,
     "preWave": false
    },
    {
     "type": "Upgrade",
     "towerName": "Galahad",
     "seqId": 14,
     "toLevel": 5,
     "t": 680.4214,
     "wave": 33,
     "preWave": false
    },
    {
     "type": "Upgrade",
     "towerName": "Poseidon",
     "seqId": 15,
     "toLevel": 4,
     "t": 680.9733,
     "wave": 33,
     "preWave": false
    },
    {
     "type": "Upgrade",
     "towerName": "Poseidon",
     "seqId": 15,
     "toLevel": 5,
     "t": 686.0407,
     "wave": 33,
     "preWave": false
    },
    {
     "type": "Upgrade",
     "towerName": "Poseidon",
     "seqId": 16,
     "toLevel": 4,
     "t": 696.2198,
     "wave": 33,
     "preWave": false
    },
    {
     "type": "Upgrade",
     "towerName": "Poseidon",
     "seqId": 16,
     "toLevel": 5,
     "t": 698.6173,
     "wave": 33,
     "preWave": false
    },
    {
     "type": "Upgrade",
     "towerName": "Poseidon",
     "seqId": 17,
     "toLevel": 4,
     "t": 701.3688,
     "wave": 34,
     "preWave": false
    },
    {
     "type": "Upgrade",
     "towerName": "Poseidon",
     "seqId": 17,
     "toLevel": 5,
     "t": 701.9776,
     "wave": 34,
     "preWave": false
    },
    {
     "type": "Upgrade",
     "towerName": "Poseidon",
     "seqId": 18,
     "toLevel": 4,
     "t": 704.6983,
     "wave": 34,
     "preWave": false
    },
    {
     "type": "Upgrade",
     "towerName": "Poseidon",
     "seqId": 18,
     "toLevel": 5,
     "t": 708.5957,
     "wave": 34,
     "preWave": false
    },
    {
     "type": "Upgrade",
     "towerName": "Poseidon",
     "seqId": 19,
     "toLevel": 4,
     "t": 713.1121,
     "wave": 34,
     "preWave": false
    },
    {
     "type": "Upgrade",
     "towerName": "Poseidon",
     "seqId": 19,
     "toLevel": 5,
     "t": 719.0657,
     "wave": 34,
     "preWave": false
    }
   ],
   "settings": {
    "autoSkipWave": true,
    "skipDelay": 0.5,
    "stopSkipAtWave": 48
   }
  }
 }
}

]==] },
	{ id = "RaidHard4_P1", playerSlot = 1, usernamePrefix = "I", revision = 1, json = [==[
{
 "settings": {
  "asapPlayback": true,
  "autoSkills": true,
  "autoSpeed": 2,
  "autoReady": true,
  "bossAutoSellEnabled": false,
  "selectedGameplay": "RaidHard4_P1",
  "autoMatchStage": false
 },
 "gameplays": {
  "RaidHard4_P1": {
   "map": "Raid",
   "difficulty": "Hard",
   "waves": 55,
   "label": "RaidHard4_P1",
   "baseTime": 1841.6533416771151,
   "recordedAt": 1797288919,
   "towers": {
    "Dr. Omega": 3,
    "Orvann": 3,
    "Galahad": 4,
    "Poseidon (Lord)": 4,
    "Saint (Fallen)": 2
   },
   "steps": [
    {
     "type": "Place",
     "towerName": "Dr. Omega",
     "seqId": 1,
     "x": 2.7191848754882812,
     "y": 0.078,
     "z": -1.2348785400390625,
     "t": 0.0,
     "wave": 0,
     "preWave": true
    },
    {
     "type": "Place",
     "towerName": "Dr. Omega",
     "seqId": 2,
     "x": -1.7808151245117188,
     "y": 0.078,
     "z": -2.2348785400390625,
     "t": 54.2709,
     "wave": 3,
     "preWave": false
    },
    {
     "type": "Upgrade",
     "towerName": "Dr. Omega",
     "seqId": 1,
     "toLevel": 1,
     "t": 85.5032,
     "wave": 5,
     "preWave": false
    },
    {
     "type": "Place",
     "towerName": "Dr. Omega",
     "seqId": 3,
     "x": 5.719184875488281,
     "y": 0.078,
     "z": -2.7348785400390625,
     "t": 97.6922,
     "wave": 5,
     "preWave": false
    },
    {
     "type": "Place",
     "towerName": "Orvann",
     "seqId": 4,
     "x": -29.78081512451172,
     "y": 0.077,
     "z": -13.234878540039062,
     "t": 100.0204,
     "wave": 5,
     "preWave": false
    },
    {
     "type": "Place",
     "towerName": "Orvann",
     "seqId": 5,
     "x": -30.78081512451172,
     "y": 0.077,
     "z": -10.234878540039062,
     "t": 107.1223,
     "wave": 6,
     "preWave": false
    },
    {
     "type": "Place",
     "towerName": "Orvann",
     "seqId": 6,
     "x": -32.78081512451172,
     "y": 0.077,
     "z": -14.234878540039062,
     "t": 107.8893,
     "wave": 6,
     "preWave": false
    },
    {
     "type": "Upgrade",
     "towerName": "Orvann",
     "seqId": 4,
     "toLevel": 1,
     "t": 112.0961,
     "wave": 6,
     "preWave": false
    },
    {
     "type": "Upgrade",
     "towerName": "Orvann",
     "seqId": 5,
     "toLevel": 1,
     "t": 118.9832,
     "wave": 6,
     "preWave": false
    },
    {
     "type": "Upgrade",
     "towerName": "Orvann",
     "seqId": 6,
     "toLevel": 1,
     "t": 127.9764,
     "wave": 7,
     "preWave": false
    },
    {
     "type": "Upgrade",
     "towerName": "Dr. Omega",
     "seqId": 2,
     "toLevel": 1,
     "t": 131.2773,
     "wave": 7,
     "preWave": false
    },
    {
     "type": "Upgrade",
     "towerName": "Dr. Omega",
     "seqId": 3,
     "toLevel": 1,
     "t": 145.9995,
     "wave": 7,
     "preWave": false
    },
    {
     "type": "Upgrade",
     "towerName": "Orvann",
     "seqId": 4,
     "toLevel": 2,
     "t": 149.3368,
     "wave": 8,
     "preWave": false
    },
    {
     "type": "Upgrade",
     "towerName": "Orvann",
     "seqId": 5,
     "toLevel": 2,
     "t": 155.0269,
     "wave": 8,
     "preWave": false
    },
    {
     "type": "Upgrade",
     "towerName": "Orvann",
     "seqId": 6,
     "toLevel": 2,
     "t": 161.6305,
     "wave": 8,
     "preWave": false
    },
    {
     "type": "Upgrade",
     "towerName": "Dr. Omega",
     "seqId": 1,
     "toLevel": 2,
     "t": 170.6264,
     "wave": 9,
     "preWave": false
    },
    {
     "type": "Upgrade",
     "towerName": "Dr. Omega",
     "seqId": 1,
     "toLevel": 3,
     "t": 191.9831,
     "wave": 10,
     "preWave": false
    },
    {
     "type": "Upgrade",
     "towerName": "Orvann",
     "seqId": 4,
     "toLevel": 3,
     "t": 192.6217,
     "wave": 10,
     "preWave": false
    },
    {
     "type": "Upgrade",
     "towerName": "Orvann",
     "seqId": 5,
     "toLevel": 3,
     "t": 202.8302,
     "wave": 10,
     "preWave": false
    },
    {
     "type": "Upgrade",
     "towerName": "Orvann",
     "seqId": 6,
     "toLevel": 3,
     "t": 213.0539,
     "wave": 11,
     "preWave": false
    },
    {
     "type": "Upgrade",
     "towerName": "Orvann",
     "seqId": 4,
     "toLevel": 4,
     "t": 219.0621,
     "wave": 11,
     "preWave": false
    },
    {
     "type": "Upgrade",
     "towerName": "Orvann",
     "seqId": 5,
     "toLevel": 4,
     "t": 234.3563,
     "wave": 12,
     "preWave": false
    },
    {
     "type": "Upgrade",
     "towerName": "Orvann",
     "seqId": 6,
     "toLevel": 4,
     "t": 234.9735,
     "wave": 12,
     "preWave": false
    },
    {
     "type": "Upgrade",
     "towerName": "Orvann",
     "seqId": 4,
     "toLevel": 5,
     "t": 255.6216,
     "wave": 13,
     "preWave": false
    },
    {
     "type": "Upgrade",
     "towerName": "Orvann",
     "seqId": 5,
     "toLevel": 5,
     "t": 270.9454,
     "wave": 13,
     "preWave": false
    },
    {
     "type": "Upgrade",
     "towerName": "Orvann",
     "seqId": 6,
     "toLevel": 5,
     "t": 276.6777,
     "wave": 14,
     "preWave": false
    },
    {
     "type": "Upgrade",
     "towerName": "Dr. Omega",
     "seqId": 2,
     "toLevel": 2,
     "t": 277.3315,
     "wave": 14,
     "preWave": false
    },
    {
     "type": "Upgrade",
     "towerName": "Dr. Omega",
     "seqId": 2,
     "toLevel": 3,
     "t": 282.1148,
     "wave": 14,
     "preWave": false
    },
    {
     "type": "Upgrade",
     "towerName": "Dr. Omega",
     "seqId": 3,
     "toLevel": 2,
     "t": 294.7025,
     "wave": 14,
     "preWave": false
    },
    {
     "type": "Upgrade",
     "towerName": "Dr. Omega",
     "seqId": 3,
     "toLevel": 3,
     "t": 297.9779,
     "wave": 15,
     "preWave": false
    },
    {
     "type": "Place",
     "towerName": "Galahad",
     "seqId": 7,
     "x": -7.280815124511719,
     "y": 0.078,
     "z": -19.234878540039062,
     "t": 299.2231,
     "wave": 15,
     "preWave": false
    },
    {
     "type": "Upgrade",
     "towerName": "Galahad",
     "seqId": 7,
     "toLevel": 1,
     "t": 299.8076,
     "wave": 15,
     "preWave": false
    },
    {
     "type": "Upgrade",
     "towerName": "Galahad",
     "seqId": 7,
     "toLevel": 2,
     "t": 300.3539,
     "wave": 15,
     "preWave": false
    },
    {
     "type": "Upgrade",
     "towerName": "Galahad",
     "seqId": 7,
     "toLevel": 3,
     "t": 319.2867,
     "wave": 16,
     "preWave": false
    },
    {
     "type": "Place",
     "towerName": "Galahad",
     "seqId": 8,
     "x": -5.280815124511719,
     "y": 0.078,
     "z": -22.734878540039062,
     "t": 320.1475,
     "wave": 16,
     "preWave": false
    },
    {
     "type": "Upgrade",
     "towerName": "Galahad",
     "seqId": 8,
     "toLevel": 1,
     "t": 320.7987,
     "wave": 16,
     "preWave": false
    },
    {
     "type": "Upgrade",
     "towerName": "Galahad",
     "seqId": 8,
     "toLevel": 2,
     "t": 321.4023,
     "wave": 16,
     "preWave": false
    },
    {
     "type": "Upgrade",
     "towerName": "Galahad",
     "seqId": 8,
     "toLevel": 3,
     "t": 340.615,
     "wave": 17,
     "preWave": false
    },
    {
     "type": "Place",
     "towerName": "Galahad",
     "seqId": 9,
     "x": -10.280815124511719,
     "y": 0.078,
     "z": -20.234878540039062,
     "t": 341.7679,
     "wave": 17,
     "preWave": false
    },
    {
     "type": "Upgrade",
     "towerName": "Galahad",
     "seqId": 9,
     "toLevel": 1,
     "t": 342.3108,
     "wave": 17,
     "preWave": false
    },
    {
     "type": "Upgrade",
     "towerName": "Galahad",
     "seqId": 9,
     "toLevel": 2,
     "t": 342.9411,
     "wave": 17,
     "preWave": false
    },
    {
     "type": "Upgrade",
     "towerName": "Galahad",
     "seqId": 9,
     "toLevel": 3,
     "t": 361.8504,
     "wave": 18,
     "preWave": false
    },
    {
     "type": "Place",
     "towerName": "Galahad",
     "seqId": 10,
     "x": -4.280815124511719,
     "y": 0.078,
     "z": -17.734878540039062,
     "t": 362.9278,
     "wave": 18,
     "preWave": false
    },
    {
     "type": "Upgrade",
     "towerName": "Galahad",
     "seqId": 10,
     "toLevel": 1,
     "t": 363.5783,
     "wave": 18,
     "preWave": false
    },
    {
     "type": "Upgrade",
     "towerName": "Galahad",
     "seqId": 10,
     "toLevel": 2,
     "t": 364.2058,
     "wave": 18,
     "preWave": false
    },
    {
     "type": "Upgrade",
     "towerName": "Galahad",
     "seqId": 10,
     "toLevel": 3,
     "t": 383.0475,
     "wave": 19,
     "preWave": false
    },
    {
     "type": "Place",
     "towerName": "Poseidon (Lord)",
     "seqId": 11,
     "x": 2.2191848754882812,
     "y": 0.078,
     "z": -18.234878540039062,
     "t": 384.1264,
     "wave": 19,
     "preWave": false
    },
    {
     "type": "Upgrade",
     "towerName": "Poseidon (Lord)",
     "seqId": 11,
     "toLevel": 1,
     "t": 384.7232,
     "wave": 19,
     "preWave": false
    },
    {
     "type": "Upgrade",
     "towerName": "Poseidon (Lord)",
     "seqId": 11,
     "toLevel": 2,
     "t": 385.3671,
     "wave": 19,
     "preWave": false
    },
    {
     "type": "Upgrade",
     "towerName": "Poseidon (Lord)",
     "seqId": 11,
     "toLevel": 3,
     "t": 392.2239,
     "wave": 19,
     "preWave": false
    },
    {
     "type": "Place",
     "towerName": "Poseidon (Lord)",
     "seqId": 12,
     "x": 1.2191848754882812,
     "y": 0.078,
     "z": -15.234878540039062,
     "t": 395.6466,
     "wave": 19,
     "preWave": false
    },
    {
     "type": "Upgrade",
     "towerName": "Poseidon (Lord)",
     "seqId": 12,
     "toLevel": 1,
     "t": 398.9485,
     "wave": 19,
     "preWave": false
    },
    {
     "type": "Upgrade",
     "towerName": "Poseidon (Lord)",
     "seqId": 12,
     "toLevel": 2,
     "t": 404.2933,
     "wave": 20,
     "preWave": false
    },
    {
     "type": "Upgrade",
     "towerName": "Poseidon (Lord)",
     "seqId": 12,
     "toLevel": 3,
     "t": 404.9165,
     "wave": 20,
     "preWave": false
    },
    {
     "type": "Place",
     "towerName": "Poseidon (Lord)",
     "seqId": 13,
     "x": 4.719184875488281,
     "y": 0.078,
     "z": -16.234878540039062,
     "t": 405.8728,
     "wave": 20,
     "preWave": false
    },
    {
     "type": "Upgrade",
     "towerName": "Poseidon (Lord)",
     "seqId": 13,
     "toLevel": 1,
     "t": 411.6126,
     "wave": 20,
     "preWave": false
    },
    {
     "type": "Upgrade",
     "towerName": "Poseidon (Lord)",
     "seqId": 13,
     "toLevel": 2,
     "t": 415.7706,
     "wave": 20,
     "preWave": false
    },
    {
     "type": "Upgrade",
     "towerName": "Poseidon (Lord)",
     "seqId": 13,
     "toLevel": 3,
     "t": 425.4218,
     "wave": 21,
     "preWave": false
    },
    {
     "type": "Place",
     "towerName": "Poseidon (Lord)",
     "seqId": 14,
     "x": 4.719184875488281,
     "y": 0.078,
     "z": -20.234878540039062,
     "t": 426.4424,
     "wave": 21,
     "preWave": false
    },
    {
     "type": "Upgrade",
     "towerName": "Poseidon (Lord)",
     "seqId": 14,
     "toLevel": 1,
     "t": 427.0748,
     "wave": 21,
     "preWave": false
    },
    {
     "type": "Upgrade",
     "towerName": "Poseidon (Lord)",
     "seqId": 14,
     "toLevel": 2,
     "t": 427.7052,
     "wave": 21,
     "preWave": false
    },
    {
     "type": "Upgrade",
     "towerName": "Poseidon (Lord)",
     "seqId": 14,
     "toLevel": 3,
     "t": 436.9961,
     "wave": 21,
     "preWave": false
    },
    {
     "type": "Place",
     "towerName": "Saint (Fallen)",
     "seqId": 15,
     "x": 0.21918487548828125,
     "y": 0.078,
     "z": -23.234878540039062,
     "t": 439.4455,
     "wave": 21,
     "preWave": false
    },
    {
     "type": "Upgrade",
     "towerName": "Saint (Fallen)",
     "seqId": 15,
     "toLevel": 1,
     "t": 446.6488,
     "wave": 22,
     "preWave": false
    },
    {
     "type": "Upgrade",
     "towerName": "Saint (Fallen)",
     "seqId": 15,
     "toLevel": 2,
     "t": 447.2554,
     "wave": 22,
     "preWave": false
    },
    {
     "type": "Upgrade",
     "towerName": "Saint (Fallen)",
     "seqId": 15,
     "toLevel": 3,
     "t": 447.8587,
     "wave": 22,
     "preWave": false
    },
    {
     "type": "Place",
     "towerName": "Saint (Fallen)",
     "seqId": 16,
     "x": -0.7808151245117188,
     "y": 0.078,
     "z": -26.234878540039062,
     "t": 448.8232,
     "wave": 22,
     "preWave": false
    },
    {
     "type": "Upgrade",
     "towerName": "Saint (Fallen)",
     "seqId": 16,
     "toLevel": 1,
     "t": 452.1086,
     "wave": 22,
     "preWave": false
    },
    {
     "type": "Upgrade",
     "towerName": "Saint (Fallen)",
     "seqId": 16,
     "toLevel": 2,
     "t": 458.3892,
     "wave": 22,
     "preWave": false
    },
    {
     "type": "Upgrade",
     "towerName": "Saint (Fallen)",
     "seqId": 16,
     "toLevel": 3,
     "t": 467.9332,
     "wave": 23,
     "preWave": false
    },
    {
     "type": "Upgrade",
     "towerName": "Dr. Omega",
     "seqId": 1,
     "toLevel": 4,
     "t": 468.4846,
     "wave": 23,
     "preWave": false
    },
    {
     "type": "Upgrade",
     "towerName": "Dr. Omega",
     "seqId": 1,
     "toLevel": 5,
     "t": 480.7411,
     "wave": 23,
     "preWave": false
    },
    {
     "type": "Upgrade",
     "towerName": "Dr. Omega",
     "seqId": 2,
     "toLevel": 4,
     "t": 489.165,
     "wave": 24,
     "preWave": false
    },
    {
     "type": "Upgrade",
     "towerName": "Dr. Omega",
     "seqId": 2,
     "toLevel": 5,
     "t": 494.5059,
     "wave": 24,
     "preWave": false
    },
    {
     "type": "Upgrade",
     "towerName": "Dr. Omega",
     "seqId": 3,
     "toLevel": 4,
     "t": 500.165,
     "wave": 24,
     "preWave": false
    },
    {
     "type": "Upgrade",
     "towerName": "Dr. Omega",
     "seqId": 3,
     "toLevel": 5,
     "t": 510.3891,
     "wave": 25,
     "preWave": false
    },
    {
     "type": "Upgrade",
     "towerName": "Galahad",
     "seqId": 7,
     "toLevel": 4,
     "t": 523.3083,
     "wave": 25,
     "preWave": false
    },
    {
     "type": "Upgrade",
     "towerName": "Galahad",
     "seqId": 7,
     "toLevel": 5,
     "t": 537.6818,
     "wave": 26,
     "preWave": false
    },
    {
     "type": "Upgrade",
     "towerName": "Galahad",
     "seqId": 8,
     "toLevel": 4,
     "t": 552.9481,
     "wave": 27,
     "preWave": false
    },
    {
     "type": "Upgrade",
     "towerName": "Galahad",
     "seqId": 8,
     "toLevel": 5,
     "t": 560.1447,
     "wave": 27,
     "preWave": false
    },
    {
     "type": "Upgrade",
     "towerName": "Galahad",
     "seqId": 9,
     "toLevel": 4,
     "t": 574.1964,
     "wave": 28,
     "preWave": false
    },
    {
     "type": "Upgrade",
     "towerName": "Galahad",
     "seqId": 9,
     "toLevel": 5,
     "t": 580.1864,
     "wave": 28,
     "preWave": false
    },
    {
     "type": "Upgrade",
     "towerName": "Galahad",
     "seqId": 10,
     "toLevel": 4,
     "t": 594.2689,
     "wave": 28,
     "preWave": false
    },
    {
     "type": "Upgrade",
     "towerName": "Galahad",
     "seqId": 10,
     "toLevel": 5,
     "t": 596.7198,
     "wave": 29,
     "preWave": false
    },
    {
     "type": "Upgrade",
     "towerName": "Poseidon (Lord)",
     "seqId": 11,
     "toLevel": 4,
     "t": 605.0794,
     "wave": 29,
     "preWave": false
    },
    {
     "type": "Upgrade",
     "towerName": "Poseidon (Lord)",
     "seqId": 11,
     "toLevel": 5,
     "t": 616.5319,
     "wave": 30,
     "preWave": false
    },
    {
     "type": "Upgrade",
     "towerName": "Poseidon (Lord)",
     "seqId": 12,
     "toLevel": 4,
     "t": 620.137,
     "wave": 30,
     "preWave": false
    },
    {
     "type": "Upgrade",
     "towerName": "Poseidon (Lord)",
     "seqId": 12,
     "toLevel": 5,
     "t": 630.9891,
     "wave": 30,
     "preWave": false
    },
    {
     "type": "Upgrade",
     "towerName": "Poseidon (Lord)",
     "seqId": 13,
     "toLevel": 4,
     "t": 637.8857,
     "wave": 31,
     "preWave": false
    },
    {
     "type": "Upgrade",
     "towerName": "Poseidon (Lord)",
     "seqId": 13,
     "toLevel": 5,
     "t": 638.5434,
     "wave": 31,
     "preWave": false
    },
    {
     "type": "Upgrade",
     "towerName": "Poseidon (Lord)",
     "seqId": 14,
     "toLevel": 4,
     "t": 647.5401,
     "wave": 31,
     "preWave": false
    },
    {
     "type": "Upgrade",
     "towerName": "Poseidon (Lord)",
     "seqId": 14,
     "toLevel": 5,
     "t": 657.6912,
     "wave": 31,
     "preWave": false
    },
    {
     "type": "Upgrade",
     "towerName": "Saint (Fallen)",
     "seqId": 15,
     "toLevel": 4,
     "t": 659.2217,
     "wave": 32,
     "preWave": false
    },
    {
     "type": "Upgrade",
     "towerName": "Saint (Fallen)",
     "seqId": 15,
     "toLevel": 5,
     "t": 661.3453,
     "wave": 32,
     "preWave": false
    },
    {
     "type": "Upgrade",
     "towerName": "Saint (Fallen)",
     "seqId": 16,
     "toLevel": 4,
     "t": 664.337,
     "wave": 32,
     "preWave": false
    },
    {
     "type": "Upgrade",
     "towerName": "Saint (Fallen)",
     "seqId": 16,
     "toLevel": 5,
     "t": 674.1771,
     "wave": 32,
     "preWave": false
    },
    {
     "type": "Upgrade",
     "towerName": "Poseidon (Lord)",
     "seqId": 11,
     "toLevel": 6,
     "t": 680.4996,
     "wave": 33,
     "preWave": false
    },
    {
     "type": "Upgrade",
     "towerName": "Poseidon (Lord)",
     "seqId": 12,
     "toLevel": 6,
     "t": 686.8233,
     "wave": 33,
     "preWave": false
    },
    {
     "type": "Upgrade",
     "towerName": "Poseidon (Lord)",
     "seqId": 13,
     "toLevel": 6,
     "t": 698.8192,
     "wave": 33,
     "preWave": false
    },
    {
     "type": "Upgrade",
     "towerName": "Poseidon (Lord)",
     "seqId": 14,
     "toLevel": 6,
     "t": 701.5242,
     "wave": 34,
     "preWave": false
    }
   ],
   "settings": {
    "autoSkipWave": true,
    "skipDelay": 0.5,
    "stopSkipAtWave": 46
   }
  }
 }
}

]==] },
	{ id = "RaidHard4_P2", playerSlot = 2, usernamePrefix = "V", revision = 1, json = [==[
{
 "settings": {
  "asapPlayback": true,
  "autoSkills": true,
  "autoSpeed": 2,
  "autoReady": true,
  "bossAutoSellEnabled": false,
  "selectedGameplay": "RaidHard4_P2",
  "autoMatchStage": false
 },
 "gameplays": {
  "RaidHard4_P2": {
   "map": "Raid",
   "difficulty": "Hard",
   "waves": 55,
   "label": "RaidHard4_P2",
   "baseTime": 1841.6533416771151,
   "recordedAt": 1797288919,
   "towers": {
    "Dr. Omega": 3,
    "Orvann": 3,
    "Dragon Slayer": 1,
    "Rose & Iron": 2,
    "Frost Princess": 3
   },
   "steps": [
    {
     "type": "Place",
     "towerName": "Dr. Omega",
     "seqId": 1,
     "x": -2.7808151245117188,
     "y": 0.078,
     "z": 0.7651214599609375,
     "t": 0.0,
     "wave": 0,
     "preWave": true
    },
    {
     "type": "Place",
     "towerName": "Dr. Omega",
     "seqId": 2,
     "x": 3.7191848754882812,
     "y": 0.078,
     "z": 1.7651214599609375,
     "t": 53.9469,
     "wave": 3,
     "preWave": false
    },
    {
     "type": "Upgrade",
     "towerName": "Dr. Omega",
     "seqId": 1,
     "toLevel": 1,
     "t": 85.7582,
     "wave": 5,
     "preWave": false
    },
    {
     "type": "Place",
     "towerName": "Dr. Omega",
     "seqId": 3,
     "x": -5.280815124511719,
     "y": 0.078,
     "z": -1.7348785400390625,
     "t": 98.2319,
     "wave": 5,
     "preWave": false
    },
    {
     "type": "Place",
     "towerName": "Orvann",
     "seqId": 4,
     "x": -27.28081512451172,
     "y": 0.077,
     "z": -11.234878540039062,
     "t": 99.8827,
     "wave": 5,
     "preWave": false
    },
    {
     "type": "Place",
     "towerName": "Orvann",
     "seqId": 5,
     "x": -28.78081512451172,
     "y": 0.078,
     "z": -16.234878540039062,
     "t": 107.2938,
     "wave": 6,
     "preWave": false
    },
    {
     "type": "Place",
     "towerName": "Orvann",
     "seqId": 6,
     "x": -26.28081512451172,
     "y": 0.078,
     "z": -14.234878540039062,
     "t": 108.3375,
     "wave": 6,
     "preWave": false
    },
    {
     "type": "Upgrade",
     "towerName": "Orvann",
     "seqId": 4,
     "toLevel": 1,
     "t": 111.9034,
     "wave": 6,
     "preWave": false
    },
    {
     "type": "Upgrade",
     "towerName": "Orvann",
     "seqId": 5,
     "toLevel": 1,
     "t": 119.0531,
     "wave": 6,
     "preWave": false
    },
    {
     "type": "Upgrade",
     "towerName": "Orvann",
     "seqId": 6,
     "toLevel": 1,
     "t": 128.0539,
     "wave": 7,
     "preWave": false
    },
    {
     "type": "Upgrade",
     "towerName": "Dr. Omega",
     "seqId": 2,
     "toLevel": 1,
     "t": 131.01,
     "wave": 7,
     "preWave": false
    },
    {
     "type": "Upgrade",
     "towerName": "Dr. Omega",
     "seqId": 3,
     "toLevel": 1,
     "t": 145.6614,
     "wave": 7,
     "preWave": false
    },
    {
     "type": "Upgrade",
     "towerName": "Orvann",
     "seqId": 4,
     "toLevel": 2,
     "t": 149.2798,
     "wave": 8,
     "preWave": false
    },
    {
     "type": "Upgrade",
     "towerName": "Orvann",
     "seqId": 5,
     "toLevel": 2,
     "t": 155.0182,
     "wave": 8,
     "preWave": false
    },
    {
     "type": "Upgrade",
     "towerName": "Orvann",
     "seqId": 6,
     "toLevel": 2,
     "t": 161.6365,
     "wave": 8,
     "preWave": false
    },
    {
     "type": "Upgrade",
     "towerName": "Dr. Omega",
     "seqId": 1,
     "toLevel": 2,
     "t": 170.6488,
     "wave": 9,
     "preWave": false
    },
    {
     "type": "Upgrade",
     "towerName": "Dr. Omega",
     "seqId": 1,
     "toLevel": 3,
     "t": 191.9099,
     "wave": 10,
     "preWave": false
    },
    {
     "type": "Upgrade",
     "towerName": "Orvann",
     "seqId": 4,
     "toLevel": 3,
     "t": 192.516,
     "wave": 10,
     "preWave": false
    },
    {
     "type": "Upgrade",
     "towerName": "Orvann",
     "seqId": 5,
     "toLevel": 3,
     "t": 202.7332,
     "wave": 10,
     "preWave": false
    },
    {
     "type": "Upgrade",
     "towerName": "Orvann",
     "seqId": 6,
     "toLevel": 3,
     "t": 212.919,
     "wave": 11,
     "preWave": false
    },
    {
     "type": "Place",
     "towerName": "Dragon Slayer",
     "seqId": 7,
     "x": -9.780815124511719,
     "y": 0.078,
     "z": -15.234878540039062,
     "t": 221.5287,
     "wave": 11,
     "preWave": false
    },
    {
     "type": "Upgrade",
     "towerName": "Dragon Slayer",
     "seqId": 7,
     "toLevel": 1,
     "t": 234.4249,
     "wave": 12,
     "preWave": false
    },
    {
     "type": "Upgrade",
     "towerName": "Dragon Slayer",
     "seqId": 7,
     "toLevel": 2,
     "t": 255.3928,
     "wave": 13,
     "preWave": false
    },
    {
     "type": "Upgrade",
     "towerName": "Orvann",
     "seqId": 4,
     "toLevel": 4,
     "t": 261.0911,
     "wave": 13,
     "preWave": false
    },
    {
     "type": "Upgrade",
     "towerName": "Orvann",
     "seqId": 5,
     "toLevel": 4,
     "t": 276.7271,
     "wave": 14,
     "preWave": false
    },
    {
     "type": "Upgrade",
     "towerName": "Orvann",
     "seqId": 6,
     "toLevel": 4,
     "t": 277.3839,
     "wave": 14,
     "preWave": false
    },
    {
     "type": "Upgrade",
     "towerName": "Orvann",
     "seqId": 4,
     "toLevel": 5,
     "t": 298.0559,
     "wave": 15,
     "preWave": false
    },
    {
     "type": "Upgrade",
     "towerName": "Orvann",
     "seqId": 5,
     "toLevel": 5,
     "t": 304.3434,
     "wave": 15,
     "preWave": false
    },
    {
     "type": "Upgrade",
     "towerName": "Orvann",
     "seqId": 6,
     "toLevel": 5,
     "t": 319.3655,
     "wave": 16,
     "preWave": false
    },
    {
     "type": "Upgrade",
     "towerName": "Dr. Omega",
     "seqId": 2,
     "toLevel": 2,
     "t": 319.9632,
     "wave": 16,
     "preWave": false
    },
    {
     "type": "Upgrade",
     "towerName": "Dr. Omega",
     "seqId": 2,
     "toLevel": 3,
     "t": 320.5664,
     "wave": 16,
     "preWave": false
    },
    {
     "type": "Upgrade",
     "towerName": "Dr. Omega",
     "seqId": 3,
     "toLevel": 2,
     "t": 325.7163,
     "wave": 16,
     "preWave": false
    },
    {
     "type": "Upgrade",
     "towerName": "Dr. Omega",
     "seqId": 3,
     "toLevel": 3,
     "t": 340.4271,
     "wave": 17,
     "preWave": false
    },
    {
     "type": "Place",
     "towerName": "Rose & Iron",
     "seqId": 8,
     "x": -1.7808151245117188,
     "y": 0.078,
     "z": -14.234878540039062,
     "t": 341.2739,
     "wave": 17,
     "preWave": false
    },
    {
     "type": "Upgrade",
     "towerName": "Rose & Iron",
     "seqId": 8,
     "toLevel": 1,
     "t": 341.8329,
     "wave": 17,
     "preWave": false
    },
    {
     "type": "Upgrade",
     "towerName": "Rose & Iron",
     "seqId": 8,
     "toLevel": 2,
     "t": 342.4845,
     "wave": 17,
     "preWave": false
    },
    {
     "type": "Upgrade",
     "towerName": "Rose & Iron",
     "seqId": 8,
     "toLevel": 3,
     "t": 343.0927,
     "wave": 17,
     "preWave": false
    },
    {
     "type": "Place",
     "towerName": "Rose & Iron",
     "seqId": 9,
     "x": -2.7808151245117188,
     "y": 0.078,
     "z": -11.234878540039062,
     "t": 343.9409,
     "wave": 17,
     "preWave": false
    },
    {
     "type": "Upgrade",
     "towerName": "Rose & Iron",
     "seqId": 9,
     "toLevel": 1,
     "t": 344.5764,
     "wave": 17,
     "preWave": false
    },
    {
     "type": "Upgrade",
     "towerName": "Rose & Iron",
     "seqId": 9,
     "toLevel": 2,
     "t": 347.0219,
     "wave": 17,
     "preWave": false
    },
    {
     "type": "Upgrade",
     "towerName": "Rose & Iron",
     "seqId": 9,
     "toLevel": 3,
     "t": 361.6644,
     "wave": 18,
     "preWave": false
    },
    {
     "type": "Place",
     "towerName": "Frost Princess",
     "seqId": 10,
     "x": -5.280815124511719,
     "y": 0.078,
     "z": -14.234878540039062,
     "t": 362.6601,
     "wave": 18,
     "preWave": false
    },
    {
     "type": "Upgrade",
     "towerName": "Frost Princess",
     "seqId": 10,
     "toLevel": 1,
     "t": 363.306,
     "wave": 18,
     "preWave": false
    },
    {
     "type": "Upgrade",
     "towerName": "Frost Princess",
     "seqId": 10,
     "toLevel": 2,
     "t": 363.9442,
     "wave": 18,
     "preWave": false
    },
    {
     "type": "Upgrade",
     "towerName": "Frost Princess",
     "seqId": 10,
     "toLevel": 3,
     "t": 364.5149,
     "wave": 18,
     "preWave": false
    },
    {
     "type": "Place",
     "towerName": "Frost Princess",
     "seqId": 11,
     "x": 0.7191848754882812,
     "y": 0.078,
     "z": -11.734878540039062,
     "t": 365.2778,
     "wave": 18,
     "preWave": false
    },
    {
     "type": "Upgrade",
     "towerName": "Frost Princess",
     "seqId": 11,
     "toLevel": 1,
     "t": 371.2458,
     "wave": 18,
     "preWave": false
    },
    {
     "type": "Upgrade",
     "towerName": "Frost Princess",
     "seqId": 11,
     "toLevel": 2,
     "t": 374.7868,
     "wave": 18,
     "preWave": false
    },
    {
     "type": "Upgrade",
     "towerName": "Frost Princess",
     "seqId": 11,
     "toLevel": 3,
     "t": 382.8825,
     "wave": 19,
     "preWave": false
    },
    {
     "type": "Place",
     "towerName": "Frost Princess",
     "seqId": 12,
     "x": -6.280815124511719,
     "y": 0.078,
     "z": -11.234878540039062,
     "t": 383.662,
     "wave": 19,
     "preWave": false
    },
    {
     "type": "Upgrade",
     "towerName": "Frost Princess",
     "seqId": 12,
     "toLevel": 1,
     "t": 384.2777,
     "wave": 19,
     "preWave": false
    },
    {
     "type": "Upgrade",
     "towerName": "Frost Princess",
     "seqId": 12,
     "toLevel": 2,
     "t": 384.889,
     "wave": 19,
     "preWave": false
    },
    {
     "type": "Upgrade",
     "towerName": "Frost Princess",
     "seqId": 12,
     "toLevel": 3,
     "t": 389.7473,
     "wave": 19,
     "preWave": false
    },
    {
     "type": "Upgrade",
     "towerName": "Dragon Slayer",
     "seqId": 7,
     "toLevel": 3,
     "t": 404.1567,
     "wave": 20,
     "preWave": false
    },
    {
     "type": "Upgrade",
     "towerName": "Dr. Omega",
     "seqId": 1,
     "toLevel": 4,
     "t": 404.7591,
     "wave": 20,
     "preWave": false
    },
    {
     "type": "Upgrade",
     "towerName": "Dr. Omega",
     "seqId": 1,
     "toLevel": 5,
     "t": 417.3711,
     "wave": 20,
     "preWave": false
    },
    {
     "type": "Upgrade",
     "towerName": "Dr. Omega",
     "seqId": 2,
     "toLevel": 4,
     "t": 425.4708,
     "wave": 21,
     "preWave": false
    },
    {
     "type": "Upgrade",
     "towerName": "Dr. Omega",
     "seqId": 2,
     "toLevel": 5,
     "t": 432.4094,
     "wave": 21,
     "preWave": false
    },
    {
     "type": "Upgrade",
     "towerName": "Dr. Omega",
     "seqId": 3,
     "toLevel": 4,
     "t": 439.909,
     "wave": 21,
     "preWave": false
    },
    {
     "type": "Upgrade",
     "towerName": "Dr. Omega",
     "seqId": 3,
     "toLevel": 5,
     "t": 446.7637,
     "wave": 22,
     "preWave": false
    },
    {
     "type": "Upgrade",
     "towerName": "Rose & Iron",
     "seqId": 8,
     "toLevel": 4,
     "t": 452.1891,
     "wave": 22,
     "preWave": false
    },
    {
     "type": "Upgrade",
     "towerName": "Rose & Iron",
     "seqId": 8,
     "toLevel": 5,
     "t": 467.7852,
     "wave": 23,
     "preWave": false
    },
    {
     "type": "Upgrade",
     "towerName": "Rose & Iron",
     "seqId": 9,
     "toLevel": 4,
     "t": 468.3945,
     "wave": 23,
     "preWave": false
    },
    {
     "type": "Upgrade",
     "towerName": "Rose & Iron",
     "seqId": 9,
     "toLevel": 5,
     "t": 487.0366,
     "wave": 23,
     "preWave": false
    },
    {
     "type": "Upgrade",
     "towerName": "Frost Princess",
     "seqId": 10,
     "toLevel": 4,
     "t": 489.1799,
     "wave": 24,
     "preWave": false
    },
    {
     "type": "Upgrade",
     "towerName": "Frost Princess",
     "seqId": 10,
     "toLevel": 5,
     "t": 500.6254,
     "wave": 24,
     "preWave": false
    },
    {
     "type": "Upgrade",
     "towerName": "Frost Princess",
     "seqId": 11,
     "toLevel": 4,
     "t": 510.5038,
     "wave": 25,
     "preWave": false
    },
    {
     "type": "Upgrade",
     "towerName": "Frost Princess",
     "seqId": 11,
     "toLevel": 5,
     "t": 521.657,
     "wave": 25,
     "preWave": false
    },
    {
     "type": "Upgrade",
     "towerName": "Frost Princess",
     "seqId": 12,
     "toLevel": 4,
     "t": 531.6019,
     "wave": 26,
     "preWave": false
    },
    {
     "type": "Upgrade",
     "towerName": "Frost Princess",
     "seqId": 12,
     "toLevel": 5,
     "t": 537.8802,
     "wave": 26,
     "preWave": false
    },
    {
     "type": "Upgrade",
     "towerName": "Dragon Slayer",
     "seqId": 7,
     "toLevel": 4,
     "t": 552.9058,
     "wave": 27,
     "preWave": false
    },
    {
     "type": "Upgrade",
     "towerName": "Dragon Slayer",
     "seqId": 7,
     "toLevel": 5,
     "t": 574.1777,
     "wave": 28,
     "preWave": false
    },
    {
     "type": "Upgrade",
     "towerName": "Rose & Iron",
     "seqId": 8,
     "toLevel": 6,
     "t": 580.53,
     "wave": 28,
     "preWave": false
    },
    {
     "type": "Upgrade",
     "towerName": "Rose & Iron",
     "seqId": 9,
     "toLevel": 6,
     "t": 595.1887,
     "wave": 29,
     "preWave": false
    },
    {
     "type": "Upgrade",
     "towerName": "Frost Princess",
     "seqId": 10,
     "toLevel": 6,
     "t": 601.738,
     "wave": 29,
     "preWave": false
    },
    {
     "type": "Upgrade",
     "towerName": "Frost Princess",
     "seqId": 10,
     "toLevel": 7,
     "t": 616.7811,
     "wave": 30,
     "preWave": false
    },
    {
     "type": "Upgrade",
     "towerName": "Frost Princess",
     "seqId": 11,
     "toLevel": 6,
     "t": 636.3154,
     "wave": 30,
     "preWave": false
    },
    {
     "type": "Upgrade",
     "towerName": "Frost Princess",
     "seqId": 11,
     "toLevel": 7,
     "t": 640.4763,
     "wave": 31,
     "preWave": false
    },
    {
     "type": "Upgrade",
     "towerName": "Frost Princess",
     "seqId": 12,
     "toLevel": 6,
     "t": 659.112,
     "wave": 32,
     "preWave": false
    },
    {
     "type": "Upgrade",
     "towerName": "Frost Princess",
     "seqId": 12,
     "toLevel": 7,
     "t": 662.059,
     "wave": 32,
     "preWave": false
    },
    {
     "type": "Upgrade",
     "towerName": "Dragon Slayer",
     "seqId": 7,
     "toLevel": 6,
     "t": 680.3511,
     "wave": 33,
     "preWave": false
    },
    {
     "type": "Upgrade",
     "towerName": "Dragon Slayer",
     "seqId": 7,
     "toLevel": 7,
     "t": 704.993,
     "wave": 34,
     "preWave": false
    }
   ],
   "settings": {
    "autoSkipWave": true,
    "skipDelay": 0.5,
    "stopSkipAtWave": 46
   }
  }
 }
}

]==] },
	{ id = "RaidHard4_P3", playerSlot = 3, usernamePrefix = "S", revision = 1, json = [==[
{
 "settings": {
  "asapPlayback": true,
  "autoSkills": true,
  "autoSpeed": 2,
  "autoReady": true,
  "bossAutoSellEnabled": false,
  "selectedGameplay": "RaidHard4_P3",
  "autoMatchStage": false
 },
 "gameplays": {
  "RaidHard4_P3": {
   "map": "Raid",
   "difficulty": "Hard",
   "waves": 55,
   "label": "RaidHard4_P3",
   "baseTime": 1841.6533416771151,
   "recordedAt": 1797288919,
   "towers": {
    "Elder Wizard": 3,
    "Orvann": 3,
    "Kitsune Samurai": 4,
    "Galahad": 4,
    "Poseidon": 5
   },
   "steps": [
    {
     "type": "Place",
     "towerName": "Elder Wizard",
     "seqId": 4,
     "x": -0.7808151245117188,
     "y": 0.078,
     "z": -8.734878540039062,
     "t": 0.0,
     "wave": 0,
     "preWave": true
    },
    {
     "type": "Upgrade",
     "towerName": "Elder Wizard",
     "seqId": 4,
     "toLevel": 1,
     "t": 56.4289,
     "wave": 3,
     "preWave": false
    },
    {
     "type": "Upgrade",
     "towerName": "Elder Wizard",
     "seqId": 4,
     "toLevel": 2,
     "t": 99.6703,
     "wave": 5,
     "preWave": false
    },
    {
     "type": "Place",
     "towerName": "Orvann",
     "seqId": 1,
     "x": -33.78081512451172,
     "y": 0.077,
     "z": -11.234878540039062,
     "t": 107.0328,
     "wave": 6,
     "preWave": false
    },
    {
     "type": "Place",
     "towerName": "Orvann",
     "seqId": 2,
     "x": -31.78081512451172,
     "y": 0.078,
     "z": -17.234878540039062,
     "t": 108.259,
     "wave": 6,
     "preWave": false
    },
    {
     "type": "Place",
     "towerName": "Orvann",
     "seqId": 3,
     "x": -28.28081512451172,
     "y": 0.077,
     "z": -8.234878540039062,
     "t": 112.2164,
     "wave": 6,
     "preWave": false
    },
    {
     "type": "Upgrade",
     "towerName": "Orvann",
     "seqId": 1,
     "toLevel": 1,
     "t": 119.1374,
     "wave": 6,
     "preWave": false
    },
    {
     "type": "Upgrade",
     "towerName": "Orvann",
     "seqId": 2,
     "toLevel": 1,
     "t": 128.1159,
     "wave": 7,
     "preWave": false
    },
    {
     "type": "Upgrade",
     "towerName": "Orvann",
     "seqId": 3,
     "toLevel": 1,
     "t": 128.7007,
     "wave": 7,
     "preWave": false
    },
    {
     "type": "Upgrade",
     "towerName": "Orvann",
     "seqId": 1,
     "toLevel": 2,
     "t": 133.4873,
     "wave": 7,
     "preWave": false
    },
    {
     "type": "Upgrade",
     "towerName": "Orvann",
     "seqId": 2,
     "toLevel": 2,
     "t": 144.5761,
     "wave": 7,
     "preWave": false
    },
    {
     "type": "Upgrade",
     "towerName": "Orvann",
     "seqId": 3,
     "toLevel": 2,
     "t": 149.4194,
     "wave": 8,
     "preWave": false
    },
    {
     "type": "Upgrade",
     "towerName": "Orvann",
     "seqId": 1,
     "toLevel": 3,
     "t": 158.3627,
     "wave": 8,
     "preWave": false
    },
    {
     "type": "Upgrade",
     "towerName": "Orvann",
     "seqId": 2,
     "toLevel": 3,
     "t": 170.6669,
     "wave": 9,
     "preWave": false
    },
    {
     "type": "Upgrade",
     "towerName": "Orvann",
     "seqId": 3,
     "toLevel": 3,
     "t": 171.3192,
     "wave": 9,
     "preWave": false
    },
    {
     "type": "Upgrade",
     "towerName": "Orvann",
     "seqId": 1,
     "toLevel": 4,
     "t": 191.6763,
     "wave": 10,
     "preWave": false
    },
    {
     "type": "Upgrade",
     "towerName": "Orvann",
     "seqId": 2,
     "toLevel": 4,
     "t": 192.2918,
     "wave": 10,
     "preWave": false
    },
    {
     "type": "Upgrade",
     "towerName": "Orvann",
     "seqId": 3,
     "toLevel": 4,
     "t": 213.001,
     "wave": 11,
     "preWave": false
    },
    {
     "type": "Upgrade",
     "towerName": "Orvann",
     "seqId": 1,
     "toLevel": 5,
     "t": 219.0301,
     "wave": 11,
     "preWave": false
    },
    {
     "type": "Upgrade",
     "towerName": "Orvann",
     "seqId": 2,
     "toLevel": 5,
     "t": 234.3585,
     "wave": 12,
     "preWave": false
    },
    {
     "type": "Upgrade",
     "towerName": "Orvann",
     "seqId": 3,
     "toLevel": 5,
     "t": 244.5735,
     "wave": 12,
     "preWave": false
    },
    {
     "type": "Upgrade",
     "towerName": "Elder Wizard",
     "seqId": 4,
     "toLevel": 3,
     "t": 255.6764,
     "wave": 13,
     "preWave": false
    },
    {
     "type": "Place",
     "towerName": "Elder Wizard",
     "seqId": 5,
     "x": 3.7191848754882812,
     "y": 0.078,
     "z": -13.234878540039062,
     "t": 256.7941,
     "wave": 13,
     "preWave": false
    },
    {
     "type": "Upgrade",
     "towerName": "Elder Wizard",
     "seqId": 5,
     "toLevel": 1,
     "t": 257.4535,
     "wave": 13,
     "preWave": false
    },
    {
     "type": "Upgrade",
     "towerName": "Elder Wizard",
     "seqId": 5,
     "toLevel": 2,
     "t": 258.0652,
     "wave": 13,
     "preWave": false
    },
    {
     "type": "Upgrade",
     "towerName": "Elder Wizard",
     "seqId": 5,
     "toLevel": 3,
     "t": 258.6991,
     "wave": 13,
     "preWave": false
    },
    {
     "type": "Place",
     "towerName": "Elder Wizard",
     "seqId": 6,
     "x": -4.280815124511719,
     "y": 0.078,
     "z": -8.234878540039062,
     "t": 259.924,
     "wave": 13,
     "preWave": false
    },
    {
     "type": "Upgrade",
     "towerName": "Elder Wizard",
     "seqId": 6,
     "toLevel": 1,
     "t": 260.5434,
     "wave": 13,
     "preWave": false
    },
    {
     "type": "Upgrade",
     "towerName": "Elder Wizard",
     "seqId": 6,
     "toLevel": 2,
     "t": 261.1181,
     "wave": 13,
     "preWave": false
    },
    {
     "type": "Upgrade",
     "towerName": "Elder Wizard",
     "seqId": 6,
     "toLevel": 3,
     "t": 270.983,
     "wave": 13,
     "preWave": false
    },
    {
     "type": "Place",
     "towerName": "Kitsune Samurai",
     "seqId": 7,
     "x": 2.7191848754882812,
     "y": 0.078,
     "z": -9.234878540039062,
     "t": 276.8735,
     "wave": 14,
     "preWave": false
    },
    {
     "type": "Upgrade",
     "towerName": "Kitsune Samurai",
     "seqId": 7,
     "toLevel": 1,
     "t": 277.533,
     "wave": 14,
     "preWave": false
    },
    {
     "type": "Upgrade",
     "towerName": "Kitsune Samurai",
     "seqId": 7,
     "toLevel": 2,
     "t": 278.1045,
     "wave": 14,
     "preWave": false
    },
    {
     "type": "Upgrade",
     "towerName": "Kitsune Samurai",
     "seqId": 7,
     "toLevel": 3,
     "t": 297.8582,
     "wave": 15,
     "preWave": false
    },
    {
     "type": "Place",
     "towerName": "Kitsune Samurai",
     "seqId": 8,
     "x": -9.780815124511719,
     "y": 0.078,
     "z": -11.734878540039062,
     "t": 298.7462,
     "wave": 15,
     "preWave": false
    },
    {
     "type": "Upgrade",
     "towerName": "Kitsune Samurai",
     "seqId": 8,
     "toLevel": 1,
     "t": 299.288,
     "wave": 15,
     "preWave": false
    },
    {
     "type": "Upgrade",
     "towerName": "Kitsune Samurai",
     "seqId": 8,
     "toLevel": 2,
     "t": 299.8395,
     "wave": 15,
     "preWave": false
    },
    {
     "type": "Upgrade",
     "towerName": "Kitsune Samurai",
     "seqId": 8,
     "toLevel": 3,
     "t": 319.3483,
     "wave": 16,
     "preWave": false
    },
    {
     "type": "Place",
     "towerName": "Kitsune Samurai",
     "seqId": 9,
     "x": -7.780815124511719,
     "y": 0.078,
     "z": -8.234878540039062,
     "t": 320.118,
     "wave": 16,
     "preWave": false
    },
    {
     "type": "Upgrade",
     "towerName": "Kitsune Samurai",
     "seqId": 9,
     "toLevel": 1,
     "t": 320.6716,
     "wave": 16,
     "preWave": false
    },
    {
     "type": "Upgrade",
     "towerName": "Kitsune Samurai",
     "seqId": 9,
     "toLevel": 2,
     "t": 336.2634,
     "wave": 16,
     "preWave": false
    },
    {
     "type": "Upgrade",
     "towerName": "Kitsune Samurai",
     "seqId": 9,
     "toLevel": 3,
     "t": 340.5047,
     "wave": 17,
     "preWave": false
    },
    {
     "type": "Place",
     "towerName": "Kitsune Samurai",
     "seqId": 10,
     "x": -1.7808151245117188,
     "y": 0.078,
     "z": -5.7348785400390625,
     "t": 341.703,
     "wave": 17,
     "preWave": false
    },
    {
     "type": "Upgrade",
     "towerName": "Kitsune Samurai",
     "seqId": 10,
     "toLevel": 1,
     "t": 350.6645,
     "wave": 17,
     "preWave": false
    },
    {
     "type": "Upgrade",
     "towerName": "Kitsune Samurai",
     "seqId": 10,
     "toLevel": 2,
     "t": 361.7169,
     "wave": 18,
     "preWave": false
    },
    {
     "type": "Upgrade",
     "towerName": "Kitsune Samurai",
     "seqId": 10,
     "toLevel": 3,
     "t": 371.3256,
     "wave": 18,
     "preWave": false
    },
    {
     "type": "Place",
     "towerName": "Galahad",
     "seqId": 11,
     "x": -12.280815124511719,
     "y": 0.078,
     "z": -17.734878540039062,
     "t": 372.9829,
     "wave": 18,
     "preWave": false
    },
    {
     "type": "Upgrade",
     "towerName": "Galahad",
     "seqId": 11,
     "toLevel": 1,
     "t": 379.0348,
     "wave": 18,
     "preWave": false
    },
    {
     "type": "Upgrade",
     "towerName": "Galahad",
     "seqId": 11,
     "toLevel": 2,
     "t": 382.9828,
     "wave": 19,
     "preWave": false
    },
    {
     "type": "Upgrade",
     "towerName": "Galahad",
     "seqId": 11,
     "toLevel": 3,
     "t": 383.6363,
     "wave": 19,
     "preWave": false
    },
    {
     "type": "Place",
     "towerName": "Galahad",
     "seqId": 12,
     "x": -12.780815124511719,
     "y": 0.078,
     "z": -22.234878540039062,
     "t": 384.8433,
     "wave": 19,
     "preWave": false
    },
    {
     "type": "Upgrade",
     "towerName": "Galahad",
     "seqId": 12,
     "toLevel": 1,
     "t": 393.8629,
     "wave": 19,
     "preWave": false
    },
    {
     "type": "Upgrade",
     "towerName": "Galahad",
     "seqId": 12,
     "toLevel": 2,
     "t": 404.0073,
     "wave": 20,
     "preWave": false
    },
    {
     "type": "Upgrade",
     "towerName": "Galahad",
     "seqId": 12,
     "toLevel": 3,
     "t": 404.6034,
     "wave": 20,
     "preWave": false
    },
    {
     "type": "Place",
     "towerName": "Galahad",
     "seqId": 13,
     "x": -14.780815124511719,
     "y": 0.078,
     "z": -19.734878540039062,
     "t": 405.8023,
     "wave": 20,
     "preWave": false
    },
    {
     "type": "Upgrade",
     "towerName": "Galahad",
     "seqId": 13,
     "toLevel": 1,
     "t": 406.373,
     "wave": 20,
     "preWave": false
    },
    {
     "type": "Upgrade",
     "towerName": "Galahad",
     "seqId": 13,
     "toLevel": 2,
     "t": 415.3947,
     "wave": 20,
     "preWave": false
    },
    {
     "type": "Upgrade",
     "towerName": "Galahad",
     "seqId": 13,
     "toLevel": 3,
     "t": 425.5949,
     "wave": 21,
     "preWave": false
    },
    {
     "type": "Place",
     "towerName": "Galahad",
     "seqId": 14,
     "x": -12.780815124511719,
     "y": 0.078,
     "z": -14.234878540039062,
     "t": 426.4047,
     "wave": 21,
     "preWave": false
    },
    {
     "type": "Upgrade",
     "towerName": "Galahad",
     "seqId": 14,
     "toLevel": 1,
     "t": 427.0401,
     "wave": 21,
     "preWave": false
    },
    {
     "type": "Upgrade",
     "towerName": "Galahad",
     "seqId": 14,
     "toLevel": 2,
     "t": 427.5987,
     "wave": 21,
     "preWave": false
    },
    {
     "type": "Upgrade",
     "towerName": "Galahad",
     "seqId": 14,
     "toLevel": 3,
     "t": 439.6036,
     "wave": 21,
     "preWave": false
    },
    {
     "type": "Place",
     "towerName": "Poseidon",
     "seqId": 15,
     "x": 5.719184875488281,
     "y": 0.078,
     "z": -10.734878540039062,
     "t": 441.3426,
     "wave": 21,
     "preWave": false
    },
    {
     "type": "Upgrade",
     "towerName": "Poseidon",
     "seqId": 15,
     "toLevel": 1,
     "t": 446.7156,
     "wave": 22,
     "preWave": false
    },
    {
     "type": "Upgrade",
     "towerName": "Poseidon",
     "seqId": 15,
     "toLevel": 2,
     "t": 447.2759,
     "wave": 22,
     "preWave": false
    },
    {
     "type": "Upgrade",
     "towerName": "Poseidon",
     "seqId": 15,
     "toLevel": 3,
     "t": 447.9052,
     "wave": 22,
     "preWave": false
    },
    {
     "type": "Place",
     "towerName": "Poseidon",
     "seqId": 16,
     "x": 1.7191848754882812,
     "y": 0.078,
     "z": -6.2348785400390625,
     "t": 449.1277,
     "wave": 22,
     "preWave": false
    },
    {
     "type": "Upgrade",
     "towerName": "Poseidon",
     "seqId": 16,
     "toLevel": 1,
     "t": 449.7545,
     "wave": 22,
     "preWave": false
    },
    {
     "type": "Upgrade",
     "towerName": "Poseidon",
     "seqId": 16,
     "toLevel": 2,
     "t": 450.311,
     "wave": 22,
     "preWave": false
    },
    {
     "type": "Upgrade",
     "towerName": "Poseidon",
     "seqId": 16,
     "toLevel": 3,
     "t": 456.8789,
     "wave": 22,
     "preWave": false
    },
    {
     "type": "Place",
     "towerName": "Poseidon",
     "seqId": 17,
     "x": 7.219184875488281,
     "y": 0.078,
     "z": -14.234878540039062,
     "t": 458.6103,
     "wave": 22,
     "preWave": false
    },
    {
     "type": "Upgrade",
     "towerName": "Poseidon",
     "seqId": 17,
     "toLevel": 1,
     "t": 459.177,
     "wave": 22,
     "preWave": false
    },
    {
     "type": "Upgrade",
     "towerName": "Poseidon",
     "seqId": 17,
     "toLevel": 2,
     "t": 460.3622,
     "wave": 22,
     "preWave": false
    },
    {
     "type": "Upgrade",
     "towerName": "Poseidon",
     "seqId": 17,
     "toLevel": 3,
     "t": 467.8606,
     "wave": 23,
     "preWave": false
    },
    {
     "type": "Place",
     "towerName": "Poseidon",
     "seqId": 18,
     "x": -5.280815124511719,
     "y": 0.078,
     "z": -5.2348785400390625,
     "t": 469.0226,
     "wave": 23,
     "preWave": false
    },
    {
     "type": "Upgrade",
     "towerName": "Poseidon",
     "seqId": 18,
     "toLevel": 1,
     "t": 469.5821,
     "wave": 23,
     "preWave": false
    },
    {
     "type": "Upgrade",
     "towerName": "Poseidon",
     "seqId": 18,
     "toLevel": 2,
     "t": 470.204,
     "wave": 23,
     "preWave": false
    },
    {
     "type": "Upgrade",
     "towerName": "Poseidon",
     "seqId": 18,
     "toLevel": 3,
     "t": 471.7567,
     "wave": 23,
     "preWave": false
    },
    {
     "type": "Place",
     "towerName": "Poseidon",
     "seqId": 19,
     "x": 7.219184875488281,
     "y": 0.078,
     "z": -18.234878540039062,
     "t": 474.1907,
     "wave": 23,
     "preWave": false
    },
    {
     "type": "Upgrade",
     "towerName": "Poseidon",
     "seqId": 19,
     "toLevel": 1,
     "t": 475.7336,
     "wave": 23,
     "preWave": false
    },
    {
     "type": "Upgrade",
     "towerName": "Poseidon",
     "seqId": 19,
     "toLevel": 2,
     "t": 479.3449,
     "wave": 23,
     "preWave": false
    },
    {
     "type": "Upgrade",
     "towerName": "Poseidon",
     "seqId": 19,
     "toLevel": 3,
     "t": 489.2627,
     "wave": 24,
     "preWave": false
    },
    {
     "type": "Upgrade",
     "towerName": "Elder Wizard",
     "seqId": 4,
     "toLevel": 4,
     "t": 489.813,
     "wave": 24,
     "preWave": false
    },
    {
     "type": "Upgrade",
     "towerName": "Elder Wizard",
     "seqId": 4,
     "toLevel": 5,
     "t": 494.0079,
     "wave": 24,
     "preWave": false
    },
    {
     "type": "Upgrade",
     "towerName": "Elder Wizard",
     "seqId": 5,
     "toLevel": 4,
     "t": 497.308,
     "wave": 24,
     "preWave": false
    },
    {
     "type": "Upgrade",
     "towerName": "Elder Wizard",
     "seqId": 5,
     "toLevel": 5,
     "t": 510.4897,
     "wave": 25,
     "preWave": false
    },
    {
     "type": "Upgrade",
     "towerName": "Elder Wizard",
     "seqId": 6,
     "toLevel": 4,
     "t": 511.0621,
     "wave": 25,
     "preWave": false
    },
    {
     "type": "Upgrade",
     "towerName": "Elder Wizard",
     "seqId": 6,
     "toLevel": 5,
     "t": 511.6087,
     "wave": 25,
     "preWave": false
    },
    {
     "type": "Upgrade",
     "towerName": "Kitsune Samurai",
     "seqId": 7,
     "toLevel": 4,
     "t": 531.6974,
     "wave": 26,
     "preWave": false
    },
    {
     "type": "Upgrade",
     "towerName": "Kitsune Samurai",
     "seqId": 7,
     "toLevel": 5,
     "t": 553.0467,
     "wave": 27,
     "preWave": false
    },
    {
     "type": "Upgrade",
     "towerName": "Kitsune Samurai",
     "seqId": 8,
     "toLevel": 4,
     "t": 560.2244,
     "wave": 27,
     "preWave": false
    },
    {
     "type": "Upgrade",
     "towerName": "Kitsune Samurai",
     "seqId": 8,
     "toLevel": 5,
     "t": 574.0366,
     "wave": 28,
     "preWave": false
    },
    {
     "type": "Upgrade",
     "towerName": "Kitsune Samurai",
     "seqId": 9,
     "toLevel": 4,
     "t": 588.4161,
     "wave": 28,
     "preWave": false
    },
    {
     "type": "Upgrade",
     "towerName": "Kitsune Samurai",
     "seqId": 9,
     "toLevel": 5,
     "t": 599.2521,
     "wave": 29,
     "preWave": false
    },
    {
     "type": "Upgrade",
     "towerName": "Kitsune Samurai",
     "seqId": 10,
     "toLevel": 4,
     "t": 616.3082,
     "wave": 30,
     "preWave": false
    },
    {
     "type": "Upgrade",
     "towerName": "Kitsune Samurai",
     "seqId": 10,
     "toLevel": 5,
     "t": 626.4483,
     "wave": 30,
     "preWave": false
    },
    {
     "type": "Upgrade",
     "towerName": "Galahad",
     "seqId": 11,
     "toLevel": 4,
     "t": 636.0925,
     "wave": 30,
     "preWave": false
    },
    {
     "type": "Upgrade",
     "towerName": "Galahad",
     "seqId": 11,
     "toLevel": 5,
     "t": 637.8925,
     "wave": 31,
     "preWave": false
    },
    {
     "type": "Upgrade",
     "towerName": "Galahad",
     "seqId": 12,
     "toLevel": 4,
     "t": 648.7084,
     "wave": 31,
     "preWave": false
    },
    {
     "type": "Upgrade",
     "towerName": "Galahad",
     "seqId": 12,
     "toLevel": 5,
     "t": 659.1611,
     "wave": 32,
     "preWave": false
    },
    {
     "type": "Upgrade",
     "towerName": "Galahad",
     "seqId": 13,
     "toLevel": 4,
     "t": 660.0179,
     "wave": 32,
     "preWave": false
    },
    {
     "type": "Upgrade",
     "towerName": "Galahad",
     "seqId": 13,
     "toLevel": 5,
     "t": 664.8631,
     "wave": 32,
     "preWave": false
    },
    {
     "type": "Upgrade",
     "towerName": "Galahad",
     "seqId": 14,
     "toLevel": 4,
     "t": 676.5343,
     "wave": 32,
     "preWave": false
    },
    {
     "type": "Upgrade",
     "towerName": "Galahad",
     "seqId": 14,
     "toLevel": 5,
     "t": 680.4214,
     "wave": 33,
     "preWave": false
    },
    {
     "type": "Upgrade",
     "towerName": "Poseidon",
     "seqId": 15,
     "toLevel": 4,
     "t": 680.9733,
     "wave": 33,
     "preWave": false
    },
    {
     "type": "Upgrade",
     "towerName": "Poseidon",
     "seqId": 15,
     "toLevel": 5,
     "t": 686.0407,
     "wave": 33,
     "preWave": false
    },
    {
     "type": "Upgrade",
     "towerName": "Poseidon",
     "seqId": 16,
     "toLevel": 4,
     "t": 696.2198,
     "wave": 33,
     "preWave": false
    },
    {
     "type": "Upgrade",
     "towerName": "Poseidon",
     "seqId": 16,
     "toLevel": 5,
     "t": 698.6173,
     "wave": 33,
     "preWave": false
    },
    {
     "type": "Upgrade",
     "towerName": "Poseidon",
     "seqId": 17,
     "toLevel": 4,
     "t": 701.3688,
     "wave": 34,
     "preWave": false
    },
    {
     "type": "Upgrade",
     "towerName": "Poseidon",
     "seqId": 17,
     "toLevel": 5,
     "t": 701.9776,
     "wave": 34,
     "preWave": false
    },
    {
     "type": "Upgrade",
     "towerName": "Poseidon",
     "seqId": 18,
     "toLevel": 4,
     "t": 704.6983,
     "wave": 34,
     "preWave": false
    },
    {
     "type": "Upgrade",
     "towerName": "Poseidon",
     "seqId": 18,
     "toLevel": 5,
     "t": 708.5957,
     "wave": 34,
     "preWave": false
    },
    {
     "type": "Upgrade",
     "towerName": "Poseidon",
     "seqId": 19,
     "toLevel": 4,
     "t": 713.1121,
     "wave": 34,
     "preWave": false
    },
    {
     "type": "Upgrade",
     "towerName": "Poseidon",
     "seqId": 19,
     "toLevel": 5,
     "t": 719.0657,
     "wave": 34,
     "preWave": false
    }
   ],
   "settings": {
    "autoSkipWave": true,
    "skipDelay": 0.5,
    "stopSkipAtWave": 46
   }
  }
 }
}

]==] },
	{ id = "RaidNormal3_P1", playerSlot = 1, usernamePrefix = "I", revision = 1, json = [==[
{"settings":{"asapPlayback":true,"autoSkills":true,"autoSpeed":2,"autoReady":true,"bossAutoSellEnabled":false,"selectedGameplay":"RaidNormal3_P1","autoMatchStage":false},"gameplays":{"RaidNormal3_P1":{"map":"Raid","difficulty":"Normal","waves":50,"label":"RaidNormal3_P1","baseTime":1151.067477445985,"recordedAt":1797304659,"towers":{"Dr. Omega":3,"Orvann":3,"Galahad":4,"Poseidon (Lord)":4,"Saint (Fallen)":2},"steps":[{"type":"Place","towerName":"Dr. Omega","seqId":1,"x":2.7191848754882812,"y":0.078,"z":-1.2348785400390625,"t":0.0,"wave":0,"preWave":true},{"type":"Place","towerName":"Dr. Omega","seqId":2,"x":-1.7808151245117188,"y":0.078,"z":-2.2348785400390625,"t":49.5289,"wave":3,"preWave":false},{"type":"Place","towerName":"Dr. Omega","seqId":3,"x":5.719184875488281,"y":0.078,"z":-2.7348785400390625,"t":75.0544,"wave":4,"preWave":false},{"type":"Place","towerName":"Orvann","seqId":4,"x":-29.78081512451172,"y":0.077,"z":-13.234878540039062,"t":83.8185,"wave":5,"preWave":false},{"type":"Place","towerName":"Orvann","seqId":5,"x":-30.78081512451172,"y":0.077,"z":-10.234878540039062,"t":86.1337,"wave":5,"preWave":false},{"type":"Place","towerName":"Orvann","seqId":6,"x":-32.78081512451172,"y":0.077,"z":-14.234878540039062,"t":92.9384,"wave":5,"preWave":false},{"type":"Upgrade","towerName":"Dr. Omega","seqId":1,"toLevel":1,"t":108.4837,"wave":6,"preWave":false},{"type":"Upgrade","towerName":"Orvann","seqId":4,"toLevel":1,"t":115.6714,"wave":6,"preWave":false},{"type":"Upgrade","towerName":"Orvann","seqId":5,"toLevel":1,"t":124.4076,"wave":7,"preWave":false},{"type":"Upgrade","towerName":"Orvann","seqId":6,"toLevel":1,"t":124.9699,"wave":7,"preWave":false},{"type":"Upgrade","towerName":"Dr. Omega","seqId":2,"toLevel":1,"t":144.7716,"wave":8,"preWave":false},{"type":"Upgrade","towerName":"Dr. Omega","seqId":3,"toLevel":1,"t":145.3343,"wave":8,"preWave":false},{"type":"Upgrade","towerName":"Orvann","seqId":4,"toLevel":2,"t":153.7389,"wave":8,"preWave":false},{"type":"Upgrade","towerName":"Orvann","seqId":5,"toLevel":2,"t":165.4916,"wave":9,"preWave":false},{"type":"Upgrade","towerName":"Orvann","seqId":6,"toLevel":2,"t":166.071,"wave":9,"preWave":false},{"type":"Upgrade","towerName":"Dr. Omega","seqId":1,"toLevel":2,"t":186.1476,"wave":10,"preWave":false},{"type":"Upgrade","towerName":"Dr. Omega","seqId":1,"toLevel":3,"t":200.5348,"wave":10,"preWave":false},{"type":"Upgrade","towerName":"Orvann","seqId":4,"toLevel":3,"t":206.5395,"wave":11,"preWave":false},{"type":"Upgrade","towerName":"Orvann","seqId":5,"toLevel":3,"t":218.8956,"wave":11,"preWave":false},{"type":"Upgrade","towerName":"Orvann","seqId":6,"toLevel":3,"t":227.2631,"wave":12,"preWave":false},{"type":"Upgrade","towerName":"Orvann","seqId":4,"toLevel":4,"t":237.5169,"wave":12,"preWave":false},{"type":"Upgrade","towerName":"Orvann","seqId":5,"toLevel":4,"t":247.7245,"wave":13,"preWave":false},{"type":"Upgrade","towerName":"Orvann","seqId":6,"toLevel":4,"t":256.6756,"wave":13,"preWave":false},{"type":"Upgrade","towerName":"Orvann","seqId":4,"toLevel":5,"t":268.4004,"wave":14,"preWave":false},{"type":"Upgrade","towerName":"Orvann","seqId":5,"toLevel":5,"t":289.1049,"wave":15,"preWave":false},{"type":"Upgrade","towerName":"Orvann","seqId":6,"toLevel":5,"t":289.7165,"wave":15,"preWave":false},{"type":"Upgrade","towerName":"Dr. Omega","seqId":2,"toLevel":2,"t":299.0695,"wave":15,"preWave":false},{"type":"Upgrade","towerName":"Dr. Omega","seqId":2,"toLevel":3,"t":309.5346,"wave":16,"preWave":false},{"type":"Upgrade","towerName":"Dr. Omega","seqId":3,"toLevel":2,"t":310.1342,"wave":16,"preWave":false},{"type":"Upgrade","towerName":"Dr. Omega","seqId":3,"toLevel":3,"t":310.7158,"wave":16,"preWave":false},{"type":"Place","towerName":"Galahad","seqId":7,"x":-7.280815124511719,"y":0.078,"z":-19.234878540039062,"t":311.4464,"wave":16,"preWave":false},{"type":"Upgrade","towerName":"Galahad","seqId":7,"toLevel":1,"t":312.0553,"wave":16,"preWave":false},{"type":"Upgrade","towerName":"Galahad","seqId":7,"toLevel":2,"t":330.37,"wave":17,"preWave":false},{"type":"Upgrade","towerName":"Galahad","seqId":7,"toLevel":3,"t":330.9837,"wave":17,"preWave":false},{"type":"Place","towerName":"Galahad","seqId":8,"x":-5.280815124511719,"y":0.078,"z":-22.734878540039062,"t":332.2424,"wave":17,"preWave":false},{"type":"Upgrade","towerName":"Galahad","seqId":8,"toLevel":1,"t":332.8884,"wave":17,"preWave":false},{"type":"Upgrade","towerName":"Galahad","seqId":8,"toLevel":2,"t":350.8534,"wave":18,"preWave":false},{"type":"Upgrade","towerName":"Galahad","seqId":8,"toLevel":3,"t":351.4144,"wave":18,"preWave":false},{"type":"Place","towerName":"Galahad","seqId":9,"x":-10.280815124511719,"y":0.078,"z":-20.234878540039062,"t":352.6131,"wave":18,"preWave":false},{"type":"Upgrade","towerName":"Galahad","seqId":9,"toLevel":1,"t":358.2984,"wave":18,"preWave":false},{"type":"Upgrade","towerName":"Galahad","seqId":9,"toLevel":2,"t":371.507,"wave":19,"preWave":false},{"type":"Upgrade","towerName":"Galahad","seqId":9,"toLevel":3,"t":372.1056,"wave":19,"preWave":false},{"type":"Place","towerName":"Galahad","seqId":10,"x":-4.280815124511719,"y":0.078,"z":-17.734878540039062,"t":373.0348,"wave":19,"preWave":false},{"type":"Upgrade","towerName":"Galahad","seqId":10,"toLevel":1,"t":374.5425,"wave":19,"preWave":false},{"type":"Upgrade","towerName":"Galahad","seqId":10,"toLevel":2,"t":391.9099,"wave":20,"preWave":false},{"type":"Upgrade","towerName":"Galahad","seqId":10,"toLevel":3,"t":392.5151,"wave":20,"preWave":false},{"type":"Place","towerName":"Poseidon (Lord)","seqId":11,"x":2.2191848754882812,"y":0.078,"z":-18.234878540039062,"t":393.3043,"wave":20,"preWave":false},{"type":"Upgrade","towerName":"Poseidon (Lord)","seqId":11,"toLevel":1,"t":396.9444,"wave":20,"preWave":false},{"type":"Upgrade","towerName":"Poseidon (Lord)","seqId":11,"toLevel":2,"t":405.6921,"wave":20,"preWave":false},{"type":"Upgrade","towerName":"Poseidon (Lord)","seqId":11,"toLevel":3,"t":412.5483,"wave":21,"preWave":false},{"type":"Place","towerName":"Poseidon (Lord)","seqId":12,"x":1.2191848754882812,"y":0.078,"z":-15.234878540039062,"t":413.7824,"wave":21,"preWave":false},{"type":"Upgrade","towerName":"Poseidon (Lord)","seqId":12,"toLevel":1,"t":414.3776,"wave":21,"preWave":false},{"type":"Upgrade","towerName":"Poseidon (Lord)","seqId":12,"toLevel":2,"t":418.2799,"wave":21,"preWave":false},{"type":"Upgrade","towerName":"Poseidon (Lord)","seqId":12,"toLevel":3,"t":433.2267,"wave":22,"preWave":false},{"type":"Place","towerName":"Poseidon (Lord)","seqId":13,"x":4.719184875488281,"y":0.078,"z":-16.234878540039062,"t":434.0578,"wave":22,"preWave":false},{"type":"Upgrade","towerName":"Poseidon (Lord)","seqId":13,"toLevel":1,"t":434.5985,"wave":22,"preWave":false},{"type":"Upgrade","towerName":"Poseidon (Lord)","seqId":13,"toLevel":2,"t":435.2211,"wave":22,"preWave":false},{"type":"Upgrade","towerName":"Poseidon (Lord)","seqId":13,"toLevel":3,"t":444.7619,"wave":22,"preWave":false},{"type":"Place","towerName":"Poseidon (Lord)","seqId":14,"x":4.719184875488281,"y":0.078,"z":-20.234878540039062,"t":446.5986,"wave":22,"preWave":false},{"type":"Upgrade","towerName":"Poseidon (Lord)","seqId":14,"toLevel":1,"t":453.7859,"wave":23,"preWave":false},{"type":"Upgrade","towerName":"Poseidon (Lord)","seqId":14,"toLevel":2,"t":454.3677,"wave":23,"preWave":false},{"type":"Upgrade","towerName":"Poseidon (Lord)","seqId":14,"toLevel":3,"t":454.9247,"wave":23,"preWave":false},{"type":"Place","towerName":"Saint (Fallen)","seqId":15,"x":0.21918487548828125,"y":0.078,"z":-23.234878540039062,"t":458.159,"wave":23,"preWave":false},{"type":"Upgrade","towerName":"Saint (Fallen)","seqId":15,"toLevel":1,"t":464.7165,"wave":23,"preWave":false},{"type":"Upgrade","towerName":"Saint (Fallen)","seqId":15,"toLevel":2,"t":474.3142,"wave":24,"preWave":false},{"type":"Upgrade","towerName":"Saint (Fallen)","seqId":15,"toLevel":3,"t":474.859,"wave":24,"preWave":false},{"type":"Place","towerName":"Saint (Fallen)","seqId":16,"x":-0.7808151245117188,"y":0.078,"z":-26.234878540039062,"t":475.8506,"wave":24,"preWave":false},{"type":"Upgrade","towerName":"Saint (Fallen)","seqId":16,"toLevel":1,"t":476.5041,"wave":24,"preWave":false},{"type":"Upgrade","towerName":"Saint (Fallen)","seqId":16,"toLevel":2,"t":482.8484,"wave":24,"preWave":false},{"type":"Upgrade","towerName":"Saint (Fallen)","seqId":16,"toLevel":3,"t":495.173,"wave":25,"preWave":false},{"type":"Upgrade","towerName":"Dr. Omega","seqId":1,"toLevel":4,"t":495.7651,"wave":25,"preWave":false},{"type":"Upgrade","towerName":"Dr. Omega","seqId":1,"toLevel":5,"t":514.6522,"wave":25,"preWave":false},{"type":"Upgrade","towerName":"Dr. Omega","seqId":2,"toLevel":4,"t":515.5931,"wave":26,"preWave":false},{"type":"Upgrade","towerName":"Dr. Omega","seqId":2,"toLevel":5,"t":520.3403,"wave":26,"preWave":false},{"type":"Upgrade","towerName":"Dr. Omega","seqId":3,"toLevel":4,"t":533.2426,"wave":26,"preWave":false},{"type":"Upgrade","towerName":"Dr. Omega","seqId":3,"toLevel":5,"t":536.2143,"wave":27,"preWave":false},{"type":"Upgrade","towerName":"Galahad","seqId":7,"toLevel":4,"t":547.9191,"wave":27,"preWave":false},{"type":"Upgrade","towerName":"Galahad","seqId":7,"toLevel":5,"t":561.9593,"wave":28,"preWave":false},{"type":"Upgrade","towerName":"Galahad","seqId":8,"toLevel":4,"t":577.5039,"wave":29,"preWave":false},{"type":"Upgrade","towerName":"Galahad","seqId":8,"toLevel":5,"t":583.1642,"wave":29,"preWave":false},{"type":"Upgrade","towerName":"Galahad","seqId":9,"toLevel":4,"t":598.1271,"wave":30,"preWave":false},{"type":"Upgrade","towerName":"Galahad","seqId":9,"toLevel":5,"t":613.385,"wave":30,"preWave":false},{"type":"Upgrade","towerName":"Galahad","seqId":10,"toLevel":4,"t":618.815,"wave":31,"preWave":false},{"type":"Upgrade","towerName":"Galahad","seqId":10,"toLevel":5,"t":631.6943,"wave":31,"preWave":false},{"type":"Upgrade","towerName":"Poseidon (Lord)","seqId":11,"toLevel":4,"t":638.3053,"wave":31,"preWave":false},{"type":"Upgrade","towerName":"Poseidon (Lord)","seqId":11,"toLevel":5,"t":639.2217,"wave":32,"preWave":false},{"type":"Upgrade","towerName":"Poseidon (Lord)","seqId":12,"toLevel":4,"t":649.0724,"wave":32,"preWave":false},{"type":"Upgrade","towerName":"Poseidon (Lord)","seqId":12,"toLevel":5,"t":658.9814,"wave":32,"preWave":false},{"type":"Upgrade","towerName":"Poseidon (Lord)","seqId":13,"toLevel":4,"t":659.9103,"wave":33,"preWave":false},{"type":"Upgrade","towerName":"Poseidon (Lord)","seqId":13,"toLevel":5,"t":672.539,"wave":33,"preWave":false},{"type":"Upgrade","towerName":"Poseidon (Lord)","seqId":14,"toLevel":4,"t":676.7586,"wave":33,"preWave":false},{"type":"Upgrade","towerName":"Poseidon (Lord)","seqId":14,"toLevel":5,"t":680.3432,"wave":34,"preWave":false},{"type":"Upgrade","towerName":"Saint (Fallen)","seqId":15,"toLevel":4,"t":681.5025,"wave":34,"preWave":false},{"type":"Upgrade","towerName":"Saint (Fallen)","seqId":15,"toLevel":5,"t":691.0959,"wave":34,"preWave":false},{"type":"Upgrade","towerName":"Saint (Fallen)","seqId":16,"toLevel":4,"t":698.2589,"wave":34,"preWave":false},{"type":"Upgrade","towerName":"Saint (Fallen)","seqId":16,"toLevel":5,"t":700.9663,"wave":35,"preWave":false},{"type":"Upgrade","towerName":"Poseidon (Lord)","seqId":11,"toLevel":6,"t":711.1905,"wave":35,"preWave":false},{"type":"Upgrade","towerName":"Poseidon (Lord)","seqId":12,"toLevel":6,"t":721.7462,"wave":36,"preWave":false},{"type":"Upgrade","towerName":"Poseidon (Lord)","seqId":13,"toLevel":6,"t":725.084,"wave":36,"preWave":false},{"type":"Upgrade","towerName":"Poseidon (Lord)","seqId":14,"toLevel":6,"t":734.6492,"wave":36,"preWave":false}],"settings":{"autoSkipWave":true,"skipDelay":0.1,"stopSkipAtWave":0}}}}

]==] },
	{ id = "RaidNormal3_P2", playerSlot = 2, usernamePrefix = "V", revision = 1, json = [==[
{"settings":{"asapPlayback":true,"autoSkills":true,"autoSpeed":2,"autoReady":true,"bossAutoSellEnabled":false,"selectedGameplay":"RaidNormal3_P2","autoMatchStage":false},"gameplays":{"RaidNormal3_P2":{"map":"Raid","difficulty":"Normal","waves":50,"label":"RaidNormal3_P2","baseTime":1151.067477445985,"recordedAt":1797304659,"towers":{"Dr. Omega":3,"Orvann":3,"Dragon Slayer":1,"Kitsune Samurai":4,"Frost Princess":3},"steps":[{"type":"Place","towerName":"Dr. Omega","seqId":1,"x":-2.7808151245117188,"y":0.078,"z":0.7651214599609375,"t":0.0,"wave":0,"preWave":true},{"type":"Place","towerName":"Dr. Omega","seqId":2,"x":3.7191848754882812,"y":0.078,"z":1.7651214599609375,"t":49.7229,"wave":3,"preWave":false},{"type":"Place","towerName":"Dr. Omega","seqId":3,"x":-5.280815124511719,"y":0.078,"z":-1.7348785400390625,"t":75.0693,"wave":4,"preWave":false},{"type":"Place","towerName":"Orvann","seqId":4,"x":-27.28081512451172,"y":0.077,"z":-11.234878540039062,"t":83.4478,"wave":5,"preWave":false},{"type":"Place","towerName":"Orvann","seqId":5,"x":-28.78081512451172,"y":0.078,"z":-16.234878540039062,"t":86.2459,"wave":5,"preWave":false},{"type":"Place","towerName":"Orvann","seqId":6,"x":-26.28081512451172,"y":0.078,"z":-14.234878540039062,"t":93.4674,"wave":5,"preWave":false},{"type":"Upgrade","towerName":"Dr. Omega","seqId":1,"toLevel":1,"t":108.5218,"wave":6,"preWave":false},{"type":"Upgrade","towerName":"Orvann","seqId":4,"toLevel":1,"t":115.6772,"wave":6,"preWave":false},{"type":"Upgrade","towerName":"Orvann","seqId":5,"toLevel":1,"t":124.3939,"wave":7,"preWave":false},{"type":"Upgrade","towerName":"Orvann","seqId":6,"toLevel":1,"t":124.9892,"wave":7,"preWave":false},{"type":"Upgrade","towerName":"Dr. Omega","seqId":2,"toLevel":1,"t":144.7994,"wave":8,"preWave":false},{"type":"Upgrade","towerName":"Dr. Omega","seqId":3,"toLevel":1,"t":145.4206,"wave":8,"preWave":false},{"type":"Upgrade","towerName":"Orvann","seqId":4,"toLevel":2,"t":153.8024,"wave":8,"preWave":false},{"type":"Upgrade","towerName":"Orvann","seqId":5,"toLevel":2,"t":165.514,"wave":9,"preWave":false},{"type":"Upgrade","towerName":"Orvann","seqId":6,"toLevel":2,"t":166.1107,"wave":9,"preWave":false},{"type":"Upgrade","towerName":"Dr. Omega","seqId":1,"toLevel":2,"t":185.9131,"wave":10,"preWave":false},{"type":"Upgrade","towerName":"Dr. Omega","seqId":1,"toLevel":3,"t":200.6437,"wave":10,"preWave":false},{"type":"Upgrade","towerName":"Orvann","seqId":4,"toLevel":3,"t":206.6192,"wave":11,"preWave":false},{"type":"Upgrade","towerName":"Orvann","seqId":5,"toLevel":3,"t":218.8978,"wave":11,"preWave":false},{"type":"Upgrade","towerName":"Orvann","seqId":6,"toLevel":3,"t":227.2905,"wave":12,"preWave":false},{"type":"Place","towerName":"Dragon Slayer","seqId":7,"x":-9.780815124511719,"y":0.078,"z":-15.234878540039062,"t":240.2708,"wave":12,"preWave":false},{"type":"Upgrade","towerName":"Dragon Slayer","seqId":7,"toLevel":1,"t":247.7532,"wave":13,"preWave":false},{"type":"Upgrade","towerName":"Dragon Slayer","seqId":7,"toLevel":2,"t":268.4115,"wave":14,"preWave":false},{"type":"Upgrade","towerName":"Orvann","seqId":4,"toLevel":4,"t":289.1281,"wave":15,"preWave":false},{"type":"Upgrade","towerName":"Orvann","seqId":5,"toLevel":4,"t":289.6718,"wave":15,"preWave":false},{"type":"Upgrade","towerName":"Orvann","seqId":6,"toLevel":4,"t":309.7499,"wave":16,"preWave":false},{"type":"Upgrade","towerName":"Orvann","seqId":4,"toLevel":5,"t":316.3621,"wave":16,"preWave":false},{"type":"Upgrade","towerName":"Orvann","seqId":5,"toLevel":5,"t":330.1652,"wave":17,"preWave":false},{"type":"Upgrade","towerName":"Orvann","seqId":6,"toLevel":5,"t":337.9721,"wave":17,"preWave":false},{"type":"Upgrade","towerName":"Dr. Omega","seqId":2,"toLevel":2,"t":350.9235,"wave":18,"preWave":false},{"type":"Upgrade","towerName":"Dr. Omega","seqId":2,"toLevel":3,"t":351.564,"wave":18,"preWave":false},{"type":"Upgrade","towerName":"Dr. Omega","seqId":3,"toLevel":2,"t":352.1044,"wave":18,"preWave":false},{"type":"Upgrade","towerName":"Dr. Omega","seqId":3,"toLevel":3,"t":352.6736,"wave":18,"preWave":false},{"type":"Place","towerName":"Kitsune Samurai","seqId":8,"x":-1.7808151245117188,"y":0.078,"z":-14.234878540039062,"t":353.5287,"wave":18,"preWave":false},{"type":"Upgrade","towerName":"Kitsune Samurai","seqId":8,"toLevel":1,"t":358.3373,"wave":18,"preWave":false},{"type":"Upgrade","towerName":"Kitsune Samurai","seqId":8,"toLevel":2,"t":371.5802,"wave":19,"preWave":false},{"type":"Upgrade","towerName":"Kitsune Samurai","seqId":8,"toLevel":3,"t":374.8825,"wave":19,"preWave":false},{"type":"Place","towerName":"Kitsune Samurai","seqId":9,"x":-2.7808151245117188,"y":0.078,"z":-11.234878540039062,"t":382.1805,"wave":19,"preWave":false},{"type":"Upgrade","towerName":"Kitsune Samurai","seqId":9,"toLevel":1,"t":387.6243,"wave":19,"preWave":false},{"type":"Upgrade","towerName":"Kitsune Samurai","seqId":9,"toLevel":2,"t":392.1263,"wave":20,"preWave":false},{"type":"Upgrade","towerName":"Kitsune Samurai","seqId":9,"toLevel":3,"t":404.6881,"wave":20,"preWave":false},{"type":"Place","towerName":"Kitsune Samurai","seqId":10,"x":-5.280815124511719,"y":0.078,"z":-14.234878540039062,"t":407.9377,"wave":20,"preWave":false},{"type":"Upgrade","towerName":"Kitsune Samurai","seqId":10,"toLevel":1,"t":412.7494,"wave":21,"preWave":false},{"type":"Upgrade","towerName":"Kitsune Samurai","seqId":10,"toLevel":2,"t":413.3585,"wave":21,"preWave":false},{"type":"Upgrade","towerName":"Kitsune Samurai","seqId":10,"toLevel":3,"t":428.6848,"wave":21,"preWave":false},{"type":"Place","towerName":"Kitsune Samurai","seqId":11,"x":0.7191848754882812,"y":0.078,"z":-11.734878540039062,"t":433.8383,"wave":22,"preWave":false},{"type":"Upgrade","towerName":"Kitsune Samurai","seqId":11,"toLevel":1,"t":434.4225,"wave":22,"preWave":false},{"type":"Upgrade","towerName":"Kitsune Samurai","seqId":11,"toLevel":2,"t":435.0473,"wave":22,"preWave":false},{"type":"Upgrade","towerName":"Kitsune Samurai","seqId":11,"toLevel":3,"t":453.9809,"wave":23,"preWave":false},{"type":"Place","towerName":"Frost Princess","seqId":12,"x":-6.280815124511719,"y":0.078,"z":-11.234878540039062,"t":455.0166,"wave":23,"preWave":false},{"type":"Upgrade","towerName":"Frost Princess","seqId":12,"toLevel":1,"t":455.6635,"wave":23,"preWave":false},{"type":"Upgrade","towerName":"Frost Princess","seqId":12,"toLevel":2,"t":456.2693,"wave":23,"preWave":false},{"type":"Upgrade","towerName":"Frost Princess","seqId":12,"toLevel":3,"t":456.9251,"wave":23,"preWave":false},{"type":"Place","towerName":"Frost Princess","seqId":13,"x":-0.7808151245117188,"y":0.078,"z":-8.734878540039062,"t":457.8326,"wave":23,"preWave":false},{"type":"Upgrade","towerName":"Frost Princess","seqId":13,"toLevel":1,"t":461.1535,"wave":23,"preWave":false},{"type":"Upgrade","towerName":"Frost Princess","seqId":13,"toLevel":2,"t":467.2041,"wave":23,"preWave":false},{"type":"Upgrade","towerName":"Frost Princess","seqId":13,"toLevel":3,"t":474.459,"wave":24,"preWave":false},{"type":"Place","towerName":"Frost Princess","seqId":14,"x":3.7191848754882812,"y":0.078,"z":-13.234878540039062,"t":475.365,"wave":24,"preWave":false},{"type":"Upgrade","towerName":"Frost Princess","seqId":14,"toLevel":1,"t":475.984,"wave":24,"preWave":false},{"type":"Upgrade","towerName":"Frost Princess","seqId":14,"toLevel":2,"t":476.6015,"wave":24,"preWave":false},{"type":"Upgrade","towerName":"Frost Princess","seqId":14,"toLevel":3,"t":478.9826,"wave":24,"preWave":false},{"type":"Upgrade","towerName":"Dragon Slayer","seqId":7,"toLevel":3,"t":495.1781,"wave":25,"preWave":false},{"type":"Upgrade","towerName":"Dr. Omega","seqId":1,"toLevel":4,"t":495.7218,"wave":25,"preWave":false},{"type":"Upgrade","towerName":"Dr. Omega","seqId":1,"toLevel":5,"t":515.5168,"wave":26,"preWave":false},{"type":"Upgrade","towerName":"Dr. Omega","seqId":2,"toLevel":4,"t":516.0838,"wave":26,"preWave":false},{"type":"Upgrade","towerName":"Dr. Omega","seqId":2,"toLevel":5,"t":520.8422,"wave":26,"preWave":false},{"type":"Upgrade","towerName":"Dr. Omega","seqId":3,"toLevel":4,"t":534.0445,"wave":26,"preWave":false},{"type":"Upgrade","towerName":"Dr. Omega","seqId":3,"toLevel":5,"t":536.1971,"wave":27,"preWave":false},{"type":"Upgrade","towerName":"Kitsune Samurai","seqId":8,"toLevel":4,"t":556.9413,"wave":28,"preWave":false},{"type":"Upgrade","towerName":"Kitsune Samurai","seqId":8,"toLevel":5,"t":570.7553,"wave":28,"preWave":false},{"type":"Upgrade","towerName":"Kitsune Samurai","seqId":9,"toLevel":4,"t":577.3611,"wave":29,"preWave":false},{"type":"Upgrade","towerName":"Kitsune Samurai","seqId":9,"toLevel":5,"t":598.0638,"wave":30,"preWave":false},{"type":"Upgrade","towerName":"Kitsune Samurai","seqId":10,"toLevel":4,"t":615.7461,"wave":30,"preWave":false},{"type":"Upgrade","towerName":"Kitsune Samurai","seqId":10,"toLevel":5,"t":627.1451,"wave":31,"preWave":false},{"type":"Upgrade","towerName":"Kitsune Samurai","seqId":11,"toLevel":4,"t":638.2235,"wave":31,"preWave":false},{"type":"Upgrade","towerName":"Kitsune Samurai","seqId":11,"toLevel":5,"t":649.0249,"wave":32,"preWave":false},{"type":"Upgrade","towerName":"Frost Princess","seqId":12,"toLevel":4,"t":656.7667,"wave":32,"preWave":false},{"type":"Upgrade","towerName":"Frost Princess","seqId":12,"toLevel":5,"t":659.8217,"wave":33,"preWave":false},{"type":"Upgrade","towerName":"Frost Princess","seqId":13,"toLevel":4,"t":660.4494,"wave":33,"preWave":false},{"type":"Upgrade","towerName":"Frost Princess","seqId":13,"toLevel":5,"t":673.6336,"wave":33,"preWave":false},{"type":"Upgrade","towerName":"Frost Princess","seqId":14,"toLevel":4,"t":677.5844,"wave":33,"preWave":false},{"type":"Upgrade","towerName":"Frost Princess","seqId":14,"toLevel":5,"t":680.5715,"wave":34,"preWave":false},{"type":"Upgrade","towerName":"Dragon Slayer","seqId":7,"toLevel":4,"t":689.8181,"wave":34,"preWave":false},{"type":"Upgrade","towerName":"Dragon Slayer","seqId":7,"toLevel":5,"t":700.966,"wave":35,"preWave":false},{"type":"Upgrade","towerName":"Frost Princess","seqId":12,"toLevel":6,"t":712.0589,"wave":35,"preWave":false},{"type":"Upgrade","towerName":"Frost Princess","seqId":12,"toLevel":7,"t":721.6795,"wave":36,"preWave":false},{"type":"Upgrade","towerName":"Frost Princess","seqId":13,"toLevel":6,"t":728.3272,"wave":36,"preWave":false},{"type":"Upgrade","towerName":"Frost Princess","seqId":13,"toLevel":7,"t":741.7814,"wave":37,"preWave":false},{"type":"Upgrade","towerName":"Frost Princess","seqId":14,"toLevel":6,"t":749.2987,"wave":37,"preWave":false},{"type":"Upgrade","towerName":"Frost Princess","seqId":14,"toLevel":7,"t":761.2947,"wave":37,"preWave":false},{"type":"Upgrade","towerName":"Dragon Slayer","seqId":7,"toLevel":6,"t":770.6459,"wave":38,"preWave":false},{"type":"Upgrade","towerName":"Dragon Slayer","seqId":7,"toLevel":7,"t":801.8442,"wave":39,"preWave":false}],"settings":{"autoSkipWave":true,"skipDelay":0.1,"stopSkipAtWave":0}}}}

]==] },
	{ id = "RaidNormal3_P3", playerSlot = 3, usernamePrefix = "S", revision = 1, json = [==[
{"settings":{"asapPlayback":true,"autoSkills":true,"autoSpeed":2,"autoReady":true,"bossAutoSellEnabled":false,"selectedGameplay":"RaidNormal3_P3","autoMatchStage":false},"gameplays":{"RaidNormal3_P3":{"map":"Raid","difficulty":"Normal","waves":50,"label":"RaidNormal3_P3","baseTime":1151.067477445985,"recordedAt":1797304659,"towers":{"Elder Wizard":3,"Orvann":3,"Galahad":4,"Rose & Iron":2,"Poseidon":5},"steps":[{"type":"Place","towerName":"Elder Wizard","seqId":4,"x":-4.280815124511719,"y":0.078,"z":-8.234878540039062,"t":0.0,"wave":0,"preWave":true},{"type":"Upgrade","towerName":"Elder Wizard","seqId":4,"toLevel":1,"t":54.8582,"wave":3,"preWave":false},{"type":"Place","towerName":"Orvann","seqId":1,"x":-33.78081512451172,"y":0.077,"z":-11.234878540039062,"t":62.5495,"wave":4,"preWave":false},{"type":"Place","towerName":"Orvann","seqId":2,"x":-31.78081512451172,"y":0.078,"z":-17.234878540039062,"t":70.3458,"wave":4,"preWave":false},{"type":"Place","towerName":"Orvann","seqId":3,"x":-28.28081512451172,"y":0.077,"z":-8.234878540039062,"t":83.4727,"wave":5,"preWave":false},{"type":"Upgrade","towerName":"Orvann","seqId":1,"toLevel":1,"t":84.1039,"wave":5,"preWave":false},{"type":"Upgrade","towerName":"Orvann","seqId":2,"toLevel":1,"t":92.7992,"wave":5,"preWave":false},{"type":"Upgrade","towerName":"Orvann","seqId":3,"toLevel":1,"t":103.6011,"wave":6,"preWave":false},{"type":"Upgrade","towerName":"Orvann","seqId":1,"toLevel":2,"t":104.2503,"wave":6,"preWave":false},{"type":"Upgrade","towerName":"Orvann","seqId":2,"toLevel":2,"t":124.3927,"wave":7,"preWave":false},{"type":"Upgrade","towerName":"Orvann","seqId":3,"toLevel":2,"t":124.955,"wave":7,"preWave":false},{"type":"Upgrade","towerName":"Orvann","seqId":1,"toLevel":3,"t":144.7188,"wave":8,"preWave":false},{"type":"Upgrade","towerName":"Orvann","seqId":2,"toLevel":3,"t":145.3132,"wave":8,"preWave":false},{"type":"Upgrade","towerName":"Orvann","seqId":3,"toLevel":3,"t":165.3907,"wave":9,"preWave":false},{"type":"Upgrade","towerName":"Orvann","seqId":1,"toLevel":4,"t":172.8342,"wave":9,"preWave":false},{"type":"Upgrade","towerName":"Orvann","seqId":2,"toLevel":4,"t":186.0359,"wave":10,"preWave":false},{"type":"Upgrade","towerName":"Orvann","seqId":3,"toLevel":4,"t":195.916,"wave":10,"preWave":false},{"type":"Upgrade","towerName":"Orvann","seqId":1,"toLevel":5,"t":206.7743,"wave":11,"preWave":false},{"type":"Upgrade","towerName":"Orvann","seqId":2,"toLevel":5,"t":227.1609,"wave":12,"preWave":false},{"type":"Upgrade","towerName":"Orvann","seqId":3,"toLevel":5,"t":232.8224,"wave":12,"preWave":false},{"type":"Upgrade","towerName":"Elder Wizard","seqId":4,"toLevel":2,"t":247.8761,"wave":13,"preWave":false},{"type":"Upgrade","towerName":"Elder Wizard","seqId":4,"toLevel":3,"t":248.5114,"wave":13,"preWave":false},{"type":"Place","towerName":"Elder Wizard","seqId":5,"x":2.7191848754882812,"y":0.078,"z":-9.234878540039062,"t":249.4138,"wave":13,"preWave":false},{"type":"Upgrade","towerName":"Elder Wizard","seqId":5,"toLevel":1,"t":249.9912,"wave":13,"preWave":false},{"type":"Upgrade","towerName":"Elder Wizard","seqId":5,"toLevel":2,"t":250.5856,"wave":13,"preWave":false},{"type":"Upgrade","towerName":"Elder Wizard","seqId":5,"toLevel":3,"t":251.1962,"wave":13,"preWave":false},{"type":"Place","towerName":"Elder Wizard","seqId":6,"x":-9.780815124511719,"y":0.078,"z":-11.734878540039062,"t":252.0764,"wave":13,"preWave":false},{"type":"Upgrade","towerName":"Elder Wizard","seqId":6,"toLevel":1,"t":252.6574,"wave":13,"preWave":false},{"type":"Upgrade","towerName":"Elder Wizard","seqId":6,"toLevel":2,"t":256.8056,"wave":13,"preWave":false},{"type":"Upgrade","towerName":"Elder Wizard","seqId":6,"toLevel":3,"t":268.4882,"wave":14,"preWave":false},{"type":"Place","towerName":"Galahad","seqId":7,"x":-12.280815124511719,"y":0.078,"z":-17.734878540039062,"t":269.4994,"wave":14,"preWave":false},{"type":"Upgrade","towerName":"Galahad","seqId":7,"toLevel":1,"t":270.0404,"wave":14,"preWave":false},{"type":"Upgrade","towerName":"Galahad","seqId":7,"toLevel":2,"t":270.5915,"wave":14,"preWave":false},{"type":"Upgrade","towerName":"Galahad","seqId":7,"toLevel":3,"t":289.1455,"wave":15,"preWave":false},{"type":"Place","towerName":"Galahad","seqId":8,"x":-12.780815124511719,"y":0.078,"z":-22.234878540039062,"t":289.9757,"wave":15,"preWave":false},{"type":"Upgrade","towerName":"Galahad","seqId":8,"toLevel":1,"t":290.546,"wave":15,"preWave":false},{"type":"Upgrade","towerName":"Galahad","seqId":8,"toLevel":2,"t":291.1971,"wave":15,"preWave":false},{"type":"Upgrade","towerName":"Galahad","seqId":8,"toLevel":3,"t":309.7416,"wave":16,"preWave":false},{"type":"Place","towerName":"Galahad","seqId":9,"x":-14.780815124511719,"y":0.078,"z":-19.734878540039062,"t":310.8539,"wave":16,"preWave":false},{"type":"Upgrade","towerName":"Galahad","seqId":9,"toLevel":1,"t":311.3987,"wave":16,"preWave":false},{"type":"Upgrade","towerName":"Galahad","seqId":9,"toLevel":2,"t":316.2488,"wave":16,"preWave":false},{"type":"Upgrade","towerName":"Galahad","seqId":9,"toLevel":3,"t":330.3802,"wave":17,"preWave":false},{"type":"Place","towerName":"Galahad","seqId":10,"x":-12.780815124511719,"y":0.078,"z":-14.234878540039062,"t":331.5478,"wave":17,"preWave":false},{"type":"Upgrade","towerName":"Galahad","seqId":10,"toLevel":1,"t":332.1768,"wave":17,"preWave":false},{"type":"Upgrade","towerName":"Galahad","seqId":10,"toLevel":2,"t":340.3098,"wave":17,"preWave":false},{"type":"Upgrade","towerName":"Galahad","seqId":10,"toLevel":3,"t":350.783,"wave":18,"preWave":false},{"type":"Place","towerName":"Rose & Iron","seqId":11,"x":-7.780815124511719,"y":0.078,"z":-8.234878540039062,"t":351.6055,"wave":18,"preWave":false},{"type":"Upgrade","towerName":"Rose & Iron","seqId":11,"toLevel":1,"t":352.2221,"wave":18,"preWave":false},{"type":"Upgrade","towerName":"Rose & Iron","seqId":11,"toLevel":2,"t":352.8355,"wave":18,"preWave":false},{"type":"Upgrade","towerName":"Rose & Iron","seqId":11,"toLevel":3,"t":360.9465,"wave":18,"preWave":false},{"type":"Place","towerName":"Rose & Iron","seqId":12,"x":-1.7808151245117188,"y":0.078,"z":-5.7348785400390625,"t":367.0439,"wave":18,"preWave":false},{"type":"Upgrade","towerName":"Rose & Iron","seqId":12,"toLevel":1,"t":371.5568,"wave":19,"preWave":false},{"type":"Upgrade","towerName":"Rose & Iron","seqId":12,"toLevel":2,"t":372.2044,"wave":19,"preWave":false},{"type":"Upgrade","towerName":"Rose & Iron","seqId":12,"toLevel":3,"t":372.7668,"wave":19,"preWave":false},{"type":"Place","towerName":"Poseidon","seqId":13,"x":5.719184875488281,"y":0.078,"z":-10.734878540039062,"t":373.7305,"wave":19,"preWave":false},{"type":"Upgrade","towerName":"Poseidon","seqId":13,"toLevel":1,"t":374.3534,"wave":19,"preWave":false},{"type":"Upgrade","towerName":"Poseidon","seqId":13,"toLevel":2,"t":374.9068,"wave":19,"preWave":false},{"type":"Upgrade","towerName":"Poseidon","seqId":13,"toLevel":3,"t":383.9373,"wave":19,"preWave":false},{"type":"Place","towerName":"Poseidon","seqId":14,"x":1.7191848754882812,"y":0.078,"z":-6.2348785400390625,"t":386.2181,"wave":19,"preWave":false},{"type":"Upgrade","towerName":"Poseidon","seqId":14,"toLevel":1,"t":391.8778,"wave":20,"preWave":false},{"type":"Upgrade","towerName":"Poseidon","seqId":14,"toLevel":2,"t":392.4647,"wave":20,"preWave":false},{"type":"Upgrade","towerName":"Poseidon","seqId":14,"toLevel":3,"t":393.0093,"wave":20,"preWave":false},{"type":"Place","towerName":"Poseidon","seqId":15,"x":7.219184875488281,"y":0.078,"z":-14.234878540039062,"t":394.024,"wave":20,"preWave":false},{"type":"Upgrade","towerName":"Poseidon","seqId":15,"toLevel":1,"t":394.6301,"wave":20,"preWave":false},{"type":"Upgrade","towerName":"Poseidon","seqId":15,"toLevel":2,"t":395.2018,"wave":20,"preWave":false},{"type":"Upgrade","towerName":"Poseidon","seqId":15,"toLevel":3,"t":405.7543,"wave":20,"preWave":false},{"type":"Place","towerName":"Poseidon","seqId":16,"x":-5.280815124511719,"y":0.078,"z":-5.2348785400390625,"t":413.1081,"wave":21,"preWave":false},{"type":"Upgrade","towerName":"Poseidon","seqId":16,"toLevel":1,"t":413.7004,"wave":21,"preWave":false},{"type":"Upgrade","towerName":"Poseidon","seqId":16,"toLevel":2,"t":414.2546,"wave":21,"preWave":false},{"type":"Upgrade","towerName":"Poseidon","seqId":16,"toLevel":3,"t":414.9033,"wave":21,"preWave":false},{"type":"Place","towerName":"Poseidon","seqId":17,"x":7.219184875488281,"y":0.078,"z":-18.234878540039062,"t":415.7044,"wave":21,"preWave":false},{"type":"Upgrade","towerName":"Poseidon","seqId":17,"toLevel":1,"t":416.2653,"wave":21,"preWave":false},{"type":"Upgrade","towerName":"Poseidon","seqId":17,"toLevel":2,"t":416.8498,"wave":21,"preWave":false},{"type":"Upgrade","towerName":"Poseidon","seqId":17,"toLevel":3,"t":427.3339,"wave":21,"preWave":false},{"type":"Upgrade","towerName":"Elder Wizard","seqId":4,"toLevel":4,"t":433.3371,"wave":22,"preWave":false},{"type":"Upgrade","towerName":"Elder Wizard","seqId":4,"toLevel":5,"t":433.9799,"wave":22,"preWave":false},{"type":"Upgrade","towerName":"Elder Wizard","seqId":5,"toLevel":4,"t":444.797,"wave":22,"preWave":false},{"type":"Upgrade","towerName":"Elder Wizard","seqId":5,"toLevel":5,"t":453.8266,"wave":23,"preWave":false},{"type":"Upgrade","towerName":"Elder Wizard","seqId":6,"toLevel":4,"t":454.3896,"wave":23,"preWave":false},{"type":"Upgrade","towerName":"Elder Wizard","seqId":6,"toLevel":5,"t":464.5491,"wave":23,"preWave":false},{"type":"Upgrade","towerName":"Galahad","seqId":7,"toLevel":4,"t":474.4661,"wave":24,"preWave":false},{"type":"Upgrade","towerName":"Galahad","seqId":7,"toLevel":5,"t":495.1725,"wave":25,"preWave":false},{"type":"Upgrade","towerName":"Galahad","seqId":8,"toLevel":4,"t":515.6096,"wave":26,"preWave":false},{"type":"Upgrade","towerName":"Galahad","seqId":8,"toLevel":5,"t":533.2768,"wave":26,"preWave":false},{"type":"Upgrade","towerName":"Galahad","seqId":9,"toLevel":4,"t":536.2965,"wave":27,"preWave":false},{"type":"Upgrade","towerName":"Galahad","seqId":9,"toLevel":5,"t":556.9869,"wave":28,"preWave":false},{"type":"Upgrade","towerName":"Galahad","seqId":10,"toLevel":4,"t":562.3706,"wave":28,"preWave":false},{"type":"Upgrade","towerName":"Galahad","seqId":10,"toLevel":5,"t":577.352,"wave":29,"preWave":false},{"type":"Upgrade","towerName":"Rose & Iron","seqId":11,"toLevel":4,"t":581.5702,"wave":29,"preWave":false},{"type":"Upgrade","towerName":"Rose & Iron","seqId":11,"toLevel":5,"t":598.0747,"wave":30,"preWave":false},{"type":"Upgrade","towerName":"Rose & Iron","seqId":12,"toLevel":4,"t":598.6621,"wave":30,"preWave":false},{"type":"Upgrade","towerName":"Rose & Iron","seqId":12,"toLevel":5,"t":605.2704,"wave":30,"preWave":false},{"type":"Upgrade","towerName":"Poseidon","seqId":13,"toLevel":4,"t":613.3498,"wave":30,"preWave":false},{"type":"Upgrade","towerName":"Poseidon","seqId":13,"toLevel":5,"t":618.7718,"wave":31,"preWave":false},{"type":"Upgrade","towerName":"Poseidon","seqId":14,"toLevel":4,"t":620.2813,"wave":31,"preWave":false},{"type":"Upgrade","towerName":"Poseidon","seqId":14,"toLevel":5,"t":634.0879,"wave":31,"preWave":false},{"type":"Upgrade","towerName":"Poseidon","seqId":15,"toLevel":4,"t":638.5944,"wave":31,"preWave":false},{"type":"Upgrade","towerName":"Poseidon","seqId":15,"toLevel":5,"t":639.216,"wave":32,"preWave":false},{"type":"Upgrade","towerName":"Poseidon","seqId":16,"toLevel":4,"t":646.399,"wave":32,"preWave":false},{"type":"Upgrade","towerName":"Poseidon","seqId":16,"toLevel":5,"t":658.1311,"wave":32,"preWave":false},{"type":"Upgrade","towerName":"Poseidon","seqId":17,"toLevel":4,"t":659.9403,"wave":33,"preWave":false},{"type":"Upgrade","towerName":"Poseidon","seqId":17,"toLevel":5,"t":660.8324,"wave":33,"preWave":false},{"type":"Upgrade","towerName":"Rose & Iron","seqId":11,"toLevel":6,"t":675.8228,"wave":33,"preWave":false},{"type":"Upgrade","towerName":"Rose & Iron","seqId":12,"toLevel":6,"t":680.27,"wave":34,"preWave":false}],"settings":{"autoSkipWave":true,"skipDelay":0.1,"stopSkipAtWave":0}}}}

]==] },
}

function Catalog.BuildForUsername(username: string): any
	assert(type(username) == "string", "A Roblox username is required")
	local prefix = string.upper(string.sub(username, 1, 1))
	local role = roles[prefix]
	local payload = {
		schemaVersion = 1, source = "ATD_Gameplays", usernamePrefix = prefix,
		playerSlot = role, gameplays = {},
	}
	if not role then return payload end
	for _, entry in ipairs(entries) do
		-- Filter BEFORE decoding: never instantiate another player's gameplay.
		if entry.playerSlot ~= role or entry.usernamePrefix ~= prefix then continue end
		local document = HttpService:JSONDecode(entry.json)
		local record = type(document) == "table" and type(document.gameplays) == "table" and document.gameplays[entry.id]
		assert(type(record) == "table" and type(record.steps) == "table" and #record.steps > 0, "Invalid gameplay: " .. entry.id)
		-- Older single-gameplay exports keep timing in the document header.
		if record.settings == nil and type(document.settings) == "table" then
			local cfg = document.settings
			record.settings = { autoSkipWave = cfg.autoSkipWave, skipDelay = cfg.skipDelay, stopSkipAtWave = cfg.stopSkipAtWave }
		end
		record._atdLibrary = {
			source = "ATD_Gameplays", id = entry.id, revision = entry.revision,
			playerSlot = role, usernamePrefix = prefix,
		}
		payload.gameplays[entry.id] = record
	end
	return payload
end

if mode ~= "module" then
	local player = game:GetService("Players").LocalPlayer
	assert(player, "Run ATD_Gameplays on the client")
	local payload = Catalog.BuildForUsername(player.Name)
	if not payload.playerSlot then
		warn("[ATD_Gameplays] No role for this username. I=P1, V=P2, S=P3.")
	elseif type(_G.__AetherTD_ImportGameplays) == "function" then
		local ok, message = _G.__AetherTD_ImportGameplays(payload)
		if not ok then warn("[ATD_Gameplays] " .. tostring(message)) end
	else
		_G.__AetherTD_PendingGameplays = payload
		print("[ATD_Gameplays] Matching gameplays queued. Open AetherTD_AutoFarm to add them to Saved.")
	end
end
return Catalog
