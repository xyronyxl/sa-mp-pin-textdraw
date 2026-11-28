<p align="center">
  <img src="https://capsule-render.vercel.app/api?type=waving&color=gradient&height=100&section=header" alt="Header" />
</p>

<h1 align="center">PIN Authentication System</h1>

<p align="center">
  <b>Replace default Register/Login dialog with TextDraw based UI</b>
</p>


## Features
| # | Feature | Description |
|---|---------|-------------|
| 1 | **TextDraw UI** | Replace dialog with modern visual interface |
| 2 | **4-Digit PIN** | Secure 4-digit PIN authentication |
| 3 | **PIN Confirmation** | Double entry verification during registration |
| 4 | **Visual Feedback** | Real-time PIN display with placeholder |
| 5 | **Whirlpool Security** | PIN hashed with Whirlpool encryption |
| 6 | **Clean Integration** | Minimal changes to existing gamemode |


## Installation

### 1. Add to main gamemode

```pawn
#include "./Modules/pin_system.pwn"
```

### 2. Replace dialog calls

```pawn
Old Dialog New Function
ShowDialogToPlayer(playerid, DIALOG_REGISTER) ShowPinUI(playerid, PIN_STATE_REGISTER)
ShowDialogToPlayer(playerid, DIALOG_LOGIN) ShowPinUI(playerid, PIN_STATE_LOGIN)
```

### 3. Add PIN states enum

```pawn
enum {
    PIN_STATE_NONE,
    PIN_STATE_REGISTER,
    PIN_STATE_CONFIRM,
    PIN_STATE_LOGIN
}
```

### 4. Initialize on player connect

```pawn
ResetPlayerPIN(playerid);
createpintd(playerid);
```

### 5. Handle PIN clicks in OnPlayerClickPlayerTextDraw

```pawn
if(HandlePinClicks(playerid, playertextid)) return 1;
```

### 6. Reset on disconnect

```pawn
ResetPlayerPIN(playerid);
```

### 7. Update account registration thread

```pawn
case THREAD_ACCOUNT_REGISTER:
{
    ResetPlayerPIN(extraid);
}
```


### How It Works

```text
1. CONNECT   -> Player joins server, PIN UI appears
2. REGISTER  -> Enter 4-digit PIN, confirm, then login
3. LOGIN     -> Enter PIN, validated against database
4. SUCCESS   -> Player spawns in game
```


### PIN States

```pawn
State Description
PIN_STATE_REGISTER First PIN entry for new accounts
PIN_STATE_CONFIRM Confirm PIN matches first entry
PIN_STATE_LOGIN Existing account PIN verification
```

### Variables

```pawn
Variable Description
PlayerPINState[playerid] Current PIN state
PlayerPIN[playerid][5] Stored PIN input
PlayerConfirmPIN[playerid][5] Confirmation PIN input
pinTextDraws[playerid][36] TextDraw array
```

### Dependencies

```pawn
Plugin Purpose
Whirlpool PIN hashing
MySQL Account database
Streamer TextDraw display
```


### Configuration
```text
No additional configuration needed. PIN length fixed at 4 digits.
```

### Notes
```note
· PINs are stored using Whirlpool hash
· Maximum PIN length is 4 digits
· PIN confirmation required during registration
· Temporary PIN data cleared after registration
· Existing account system remains unchanged
```


<p align="center">
  <img src="https://capsule-render.vercel.app/api?type=waving&color=gradient&height=100&section=footer" alt="Footer" />
</p>
