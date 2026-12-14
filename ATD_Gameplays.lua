-- ATD gameplay library. Includes the supplied C1E3Idle and NorthSpeed3 gameplays.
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
