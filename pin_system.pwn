#define PIN_STATE_NONE      0
#define PIN_STATE_REGISTER  1
#define PIN_STATE_CONFIRM   2
#define PIN_STATE_LOGIN     3

new PlayerPINState[MAX_PLAYERS];
new PlayerPIN[MAX_PLAYERS][5];
new PlayerConfirmPIN[MAX_PLAYERS][5];
new PlayerText:pinTextDraws[MAX_PLAYERS][36];

stock ResetPlayerPIN(playerid)
{
    PlayerPINState[playerid] = PIN_STATE_NONE;
    PlayerPIN[playerid][0] = EOS;
    PlayerConfirmPIN[playerid][0] = EOS;
    UpdatePinDisplay(playerid);
    return 1;
}

stock ShowPinUI(playerid, uiState)
{
    PlayerPINState[playerid] = uiState;
    PlayerPIN[playerid][0] = EOS;
    PlayerConfirmPIN[playerid][0] = EOS;
    UpdatePinDisplay(playerid);

    switch(uiState)
    {
        case PIN_STATE_REGISTER:
        {
            PlayerTextDrawSetString(playerid, pinTextDraws[playerid][5], "ACCOUNT CREATION");
            PlayerTextDrawSetString(playerid, pinTextDraws[playerid][31], "CONFIRM");
        }
        case PIN_STATE_CONFIRM:
        {
            PlayerTextDrawSetString(playerid, pinTextDraws[playerid][5], "ACCOUNT CREATION");
            PlayerTextDrawSetString(playerid, pinTextDraws[playerid][31], "CREATE");
        }
        case PIN_STATE_LOGIN:
        {
            PlayerTextDrawSetString(playerid, pinTextDraws[playerid][5], "ACCOUNT LOGIN");
            PlayerTextDrawSetString(playerid, pinTextDraws[playerid][31], "LOGIN");
        }
    }

    for(new i = 0; i < 36; i++)
        PlayerTextDrawShow(playerid, pinTextDraws[playerid][i]);

    SelectTextDraw(playerid, 0xFFFFFFFF);
    return 1;
}

stock HidePinUI(playerid)
{
    for(new i = 0; i < 36; i++)
        PlayerTextDrawHide(playerid, pinTextDraws[playerid][i]);

    CancelSelectTextDraw(playerid);
    PlayerPINState[playerid] = PIN_STATE_NONE;
    return 1;
}

stock UpdatePinDisplay(playerid)
{
    new display[20], length;
    if(PlayerPINState[playerid] == PIN_STATE_CONFIRM)
        length = strlen(PlayerConfirmPIN[playerid]);
    else
        length = strlen(PlayerPIN[playerid]);

    switch(length)
    {
        case 0: display = "";
        case 1: display = "X__";
        case 2: display = "X__X__";
        case 3: display = "X__X__X__";
        case 4: display = "X__X__X__X__";
    }
    PlayerTextDrawSetString(playerid, pinTextDraws[playerid][19], display);
    return 1;
}

stock AddPinDigit(playerid, digit)
{
    new buffer[5];
    if(PlayerPINState[playerid] != PIN_STATE_CONFIRM)
    {
        if(strlen(PlayerPIN[playerid]) >= 4) return 1;
        format(buffer, sizeof(buffer), "%s%d", PlayerPIN[playerid], digit);
        strcpy(PlayerPIN[playerid], buffer, sizeof(PlayerPIN[]));
    }
    else
    {
        if(strlen(PlayerConfirmPIN[playerid]) >= 4) return 1;
        format(buffer, sizeof(buffer), "%s%d", PlayerConfirmPIN[playerid], digit);
        strcpy(PlayerConfirmPIN[playerid], buffer, sizeof(PlayerConfirmPIN[]));
    }
    UpdatePinDisplay(playerid);
    return 1;
}

stock HandlePinClicks(playerid, PlayerText:playertextid)
{
    if(playertextid == pinTextDraws[playerid][7])
        AddPinDigit(playerid, 1);
    else if(playertextid == pinTextDraws[playerid][8])
        AddPinDigit(playerid, 2);
    else if(playertextid == pinTextDraws[playerid][9])
        AddPinDigit(playerid, 3);
    else if(playertextid == pinTextDraws[playerid][10])
        AddPinDigit(playerid, 4);
    else if(playertextid == pinTextDraws[playerid][11])
        AddPinDigit(playerid, 5);
    else if(playertextid == pinTextDraws[playerid][12])
        AddPinDigit(playerid, 6);
    else if(playertextid == pinTextDraws[playerid][13])
        AddPinDigit(playerid, 7);
    else if(playertextid == pinTextDraws[playerid][14])
        AddPinDigit(playerid, 8);
    else if(playertextid == pinTextDraws[playerid][15])
        AddPinDigit(playerid, 9);
    else if(playertextid == pinTextDraws[playerid][17])
        AddPinDigit(playerid, 0);
    else if(playertextid == pinTextDraws[playerid][16])
        ClearPinInput(playerid);
    else if(playertextid == pinTextDraws[playerid][18])
        ProcessPinAction(playerid);
    else
        return 0;
    return 1;
}

stock ClearPinInput(playerid)
{
    if(PlayerPINState[playerid] == PIN_STATE_CONFIRM)
        PlayerConfirmPIN[playerid][0] = EOS;
    else
        PlayerPIN[playerid][0] = EOS;
    UpdatePinDisplay(playerid);
    return 1;
}

stock ProcessPinAction(playerid)
{
    switch(PlayerPINState[playerid])
    {
        case PIN_STATE_REGISTER:
        {
            if(strlen(PlayerPIN[playerid]) != 4)
            {
                SCM(playerid, COLOR_LIGHTRED, "Please enter a 4 digit PIN.");
                return 1;
            }
            PlayerConfirmPIN[playerid][0] = EOS;
            UpdatePinDisplay(playerid);
            PlayerTextDrawSetString(playerid, pinTextDraws[playerid][19], "");
            PlayerPINState[playerid] = PIN_STATE_CONFIRM;
            PlayerTextDrawSetString(playerid, pinTextDraws[playerid][31], "CREATE");
            SCM(playerid, COLOR_YELLOW, "Please confirm your 4 digit PIN.");
            return 1;
        }
        case PIN_STATE_CONFIRM:
        {
            if(strlen(PlayerConfirmPIN[playerid]) != 4)
            {
                SCM(playerid, COLOR_LIGHTRED, "Please confirm your 4 digit PIN.");
                return 1;
            }
            if(strcmp(PlayerPIN[playerid], PlayerConfirmPIN[playerid]))
            {
                SCM(playerid, COLOR_LIGHTRED, "PIN confirmation does not match.");
                PlayerConfirmPIN[playerid][0] = EOS;
                UpdatePinDisplay(playerid);
                return 1;
            }
            SCM(playerid, COLOR_GREEN, "PIN confirmed successfully.");
            gTotalRegistered++;
            SaveServerInfo();
            new password[129];
            WP_Hash(password, sizeof(password), PlayerPIN[playerid]);
            mysql_format(connectionID, queryBuffer, sizeof(queryBuffer), "INSERT INTO users (username, password, regdate, lastlogin, ip) VALUES('%s', '%s', NOW(), NOW(), '%s')", GetPlayerNameEx(playerid), password, GetPlayerIP(playerid));
            mysql_tquery(connectionID, queryBuffer, "OnQueryFinished", "ii", THREAD_ACCOUNT_REGISTER, playerid);
            HidePinUI(playerid);
            return 1;
        }
        case PIN_STATE_LOGIN:
        {
            new specifiers[] = "%D of %M, %Y @ %k:%i", password[129];
            if(strlen(PlayerPIN[playerid]) != 4)
            {
                SCM(playerid, COLOR_LIGHTRED, "Please enter your 4 digit PIN.");
                return 1;
            }
            WP_Hash(password, sizeof(password), PlayerPIN[playerid]);
            mysql_format(connectionID, queryBuffer, sizeof(queryBuffer), "SELECT *, DATE_FORMAT(lastlogin, '%s') AS login_date FROM users WHERE username='%s' AND password='%s'", specifiers, GetPlayerNameEx(playerid), password);
            mysql_tquery(connectionID, queryBuffer, "OnQueryFinished", "ii", THREAD_PROCESS_LOGIN, playerid);
            HidePinUI(playerid);
            return 1;
        }
    }
    return 1;
}

createpintd(playerid)
{
    pinTextDraws[playerid][0] = CreatePlayerTextDraw(playerid, 246.000, 109.000, "LD_SPAC:white");
    PlayerTextDrawTextSize(playerid, pinTextDraws[playerid][0], 144.000, 250.000);
    PlayerTextDrawAlignment(playerid, pinTextDraws[playerid][0], 1);
    PlayerTextDrawColor(playerid, pinTextDraws[playerid][0], 33687807);
    PlayerTextDrawSetShadow(playerid, pinTextDraws[playerid][0], 0);
    PlayerTextDrawSetOutline(playerid, pinTextDraws[playerid][0], 0);
    PlayerTextDrawBackgroundColor(playerid, pinTextDraws[playerid][0], 255);
    PlayerTextDrawFont(playerid, pinTextDraws[playerid][0], 4);
    PlayerTextDrawSetProportional(playerid, pinTextDraws[playerid][0], 1);

    pinTextDraws[playerid][1] = CreatePlayerTextDraw(playerid, 266.000, 122.000, "LD_SPAC:white");
    PlayerTextDrawTextSize(playerid, pinTextDraws[playerid][1], 103.000, 2.000);
    PlayerTextDrawAlignment(playerid, pinTextDraws[playerid][1], 1);
    PlayerTextDrawColor(playerid, pinTextDraws[playerid][1], -1);
    PlayerTextDrawSetShadow(playerid, pinTextDraws[playerid][1], 0);
    PlayerTextDrawSetOutline(playerid, pinTextDraws[playerid][1], 0);
    PlayerTextDrawBackgroundColor(playerid, pinTextDraws[playerid][1], 255);
    PlayerTextDrawFont(playerid, pinTextDraws[playerid][1], 4);
    PlayerTextDrawSetProportional(playerid, pinTextDraws[playerid][1], 1);

    pinTextDraws[playerid][2] = CreatePlayerTextDraw(playerid, 366.000, 104.000, "/");
    PlayerTextDrawLetterSize(playerid, pinTextDraws[playerid][2], 0.509, 2.199);
    PlayerTextDrawAlignment(playerid, pinTextDraws[playerid][2], 1);
    PlayerTextDrawColor(playerid, pinTextDraws[playerid][2], -1);
    PlayerTextDrawSetShadow(playerid, pinTextDraws[playerid][2], 0);
    PlayerTextDrawSetOutline(playerid, pinTextDraws[playerid][2], 0);
    PlayerTextDrawBackgroundColor(playerid, pinTextDraws[playerid][2], 150);
    PlayerTextDrawFont(playerid, pinTextDraws[playerid][2], 3);
    PlayerTextDrawSetProportional(playerid, pinTextDraws[playerid][2], 1);

    pinTextDraws[playerid][3] = CreatePlayerTextDraw(playerid, 269.000, 104.000, "/");
    PlayerTextDrawLetterSize(playerid, pinTextDraws[playerid][3], -0.500, 2.199);
    PlayerTextDrawAlignment(playerid, pinTextDraws[playerid][3], 1);
    PlayerTextDrawColor(playerid, pinTextDraws[playerid][3], -1);
    PlayerTextDrawSetShadow(playerid, pinTextDraws[playerid][3], 0);
    PlayerTextDrawSetOutline(playerid, pinTextDraws[playerid][3], 0);
    PlayerTextDrawBackgroundColor(playerid, pinTextDraws[playerid][3], 150);
    PlayerTextDrawFont(playerid, pinTextDraws[playerid][3], 3);
    PlayerTextDrawSetProportional(playerid, pinTextDraws[playerid][3], 1);

    pinTextDraws[playerid][4] = CreatePlayerTextDraw(playerid, 276.000, 111.000, "RZ-RP");
    PlayerTextDrawLetterSize(playerid, pinTextDraws[playerid][4], 0.170, 0.999);
    PlayerTextDrawAlignment(playerid, pinTextDraws[playerid][4], 1);
    PlayerTextDrawColor(playerid, pinTextDraws[playerid][4], -1);
    PlayerTextDrawSetShadow(playerid, pinTextDraws[playerid][4], 1);
    PlayerTextDrawSetOutline(playerid, pinTextDraws[playerid][4], 1);
    PlayerTextDrawBackgroundColor(playerid, pinTextDraws[playerid][4], 150);
    PlayerTextDrawFont(playerid, pinTextDraws[playerid][4], 2);
    PlayerTextDrawSetProportional(playerid, pinTextDraws[playerid][4], 1);

    pinTextDraws[playerid][5] = CreatePlayerTextDraw(playerid, 302.000, 111.000, "ACCOUNT CREATION");
    PlayerTextDrawLetterSize(playerid, pinTextDraws[playerid][5], 0.140, 0.999);
    PlayerTextDrawAlignment(playerid, pinTextDraws[playerid][5], 1);
    PlayerTextDrawColor(playerid, pinTextDraws[playerid][5], -1);
    PlayerTextDrawSetShadow(playerid, pinTextDraws[playerid][5], 1);
    PlayerTextDrawSetOutline(playerid, pinTextDraws[playerid][5], 1);
    PlayerTextDrawBackgroundColor(playerid, pinTextDraws[playerid][5], 150);
    PlayerTextDrawFont(playerid, pinTextDraws[playerid][5], 2);
    PlayerTextDrawSetProportional(playerid, pinTextDraws[playerid][5], 1);

    pinTextDraws[playerid][6] = CreatePlayerTextDraw(playerid, 258.000, 137.000, "LD_SPAC:white");
    PlayerTextDrawTextSize(playerid, pinTextDraws[playerid][6], 123.000, 33.000);
    PlayerTextDrawAlignment(playerid, pinTextDraws[playerid][6], 1);
    PlayerTextDrawColor(playerid, pinTextDraws[playerid][6], 370549247);
    PlayerTextDrawSetShadow(playerid, pinTextDraws[playerid][6], 0);
    PlayerTextDrawSetOutline(playerid, pinTextDraws[playerid][6], 0);
    PlayerTextDrawBackgroundColor(playerid, pinTextDraws[playerid][6], 255);
    PlayerTextDrawFont(playerid, pinTextDraws[playerid][6], 4);
    PlayerTextDrawSetProportional(playerid, pinTextDraws[playerid][6], 1);

    pinTextDraws[playerid][7] = CreatePlayerTextDraw(playerid, 258.000, 175.000, "LD_SPAC:white");
    PlayerTextDrawTextSize(playerid, pinTextDraws[playerid][7], 36.000, 37.000);
    PlayerTextDrawAlignment(playerid, pinTextDraws[playerid][7], 1);
    PlayerTextDrawColor(playerid, pinTextDraws[playerid][7], 370549247);
    PlayerTextDrawSetShadow(playerid, pinTextDraws[playerid][7], 0);
    PlayerTextDrawSetOutline(playerid, pinTextDraws[playerid][7], 0);
    PlayerTextDrawBackgroundColor(playerid, pinTextDraws[playerid][7], 255);
    PlayerTextDrawFont(playerid, pinTextDraws[playerid][7], 4);
    PlayerTextDrawSetProportional(playerid, pinTextDraws[playerid][7], 1);
    PlayerTextDrawSetSelectable(playerid, pinTextDraws[playerid][7], 1);

    pinTextDraws[playerid][8] = CreatePlayerTextDraw(playerid, 302.000, 175.000, "LD_SPAC:white");
    PlayerTextDrawTextSize(playerid, pinTextDraws[playerid][8], 36.000, 37.000);
    PlayerTextDrawAlignment(playerid, pinTextDraws[playerid][8], 1);
    PlayerTextDrawColor(playerid, pinTextDraws[playerid][8], 370549247);
    PlayerTextDrawSetShadow(playerid, pinTextDraws[playerid][8], 0);
    PlayerTextDrawSetOutline(playerid, pinTextDraws[playerid][8], 0);
    PlayerTextDrawBackgroundColor(playerid, pinTextDraws[playerid][8], 255);
    PlayerTextDrawFont(playerid, pinTextDraws[playerid][8], 4);
    PlayerTextDrawSetProportional(playerid, pinTextDraws[playerid][8], 1);
    PlayerTextDrawSetSelectable(playerid, pinTextDraws[playerid][8], 1);

    pinTextDraws[playerid][9] = CreatePlayerTextDraw(playerid, 345.000, 175.000, "LD_SPAC:white");
    PlayerTextDrawTextSize(playerid, pinTextDraws[playerid][9], 36.000, 37.000);
    PlayerTextDrawAlignment(playerid, pinTextDraws[playerid][9], 1);
    PlayerTextDrawColor(playerid, pinTextDraws[playerid][9], 370549247);
    PlayerTextDrawSetShadow(playerid, pinTextDraws[playerid][9], 0);
    PlayerTextDrawSetOutline(playerid, pinTextDraws[playerid][9], 0);
    PlayerTextDrawBackgroundColor(playerid, pinTextDraws[playerid][9], 255);
    PlayerTextDrawFont(playerid, pinTextDraws[playerid][9], 4);
    PlayerTextDrawSetProportional(playerid, pinTextDraws[playerid][9], 1);
    PlayerTextDrawSetSelectable(playerid, pinTextDraws[playerid][9], 1);

    pinTextDraws[playerid][10] = CreatePlayerTextDraw(playerid, 258.000, 219.000, "LD_SPAC:white");
    PlayerTextDrawTextSize(playerid, pinTextDraws[playerid][10], 36.000, 37.000);
    PlayerTextDrawAlignment(playerid, pinTextDraws[playerid][10], 1);
    PlayerTextDrawColor(playerid, pinTextDraws[playerid][10], 370549247);
    PlayerTextDrawSetShadow(playerid, pinTextDraws[playerid][10], 0);
    PlayerTextDrawSetOutline(playerid, pinTextDraws[playerid][10], 0);
    PlayerTextDrawBackgroundColor(playerid, pinTextDraws[playerid][10], 255);
    PlayerTextDrawFont(playerid, pinTextDraws[playerid][10], 4);
    PlayerTextDrawSetProportional(playerid, pinTextDraws[playerid][10], 1);
    PlayerTextDrawSetSelectable(playerid, pinTextDraws[playerid][10], 1);

    pinTextDraws[playerid][11] = CreatePlayerTextDraw(playerid, 302.000, 219.000, "LD_SPAC:white");
    PlayerTextDrawTextSize(playerid, pinTextDraws[playerid][11], 36.000, 37.000);
    PlayerTextDrawAlignment(playerid, pinTextDraws[playerid][11], 1);
    PlayerTextDrawColor(playerid, pinTextDraws[playerid][11], 370549247);
    PlayerTextDrawSetShadow(playerid, pinTextDraws[playerid][11], 0);
    PlayerTextDrawSetOutline(playerid, pinTextDraws[playerid][11], 0);
    PlayerTextDrawBackgroundColor(playerid, pinTextDraws[playerid][11], 255);
    PlayerTextDrawFont(playerid, pinTextDraws[playerid][11], 4);
    PlayerTextDrawSetProportional(playerid, pinTextDraws[playerid][11], 1);
    PlayerTextDrawSetSelectable(playerid, pinTextDraws[playerid][11], 1);

    pinTextDraws[playerid][12] = CreatePlayerTextDraw(playerid, 345.000, 219.000, "LD_SPAC:white");
    PlayerTextDrawTextSize(playerid, pinTextDraws[playerid][12], 36.000, 37.000);
    PlayerTextDrawAlignment(playerid, pinTextDraws[playerid][12], 1);
    PlayerTextDrawColor(playerid, pinTextDraws[playerid][12], 370549247);
    PlayerTextDrawSetShadow(playerid, pinTextDraws[playerid][12], 0);
    PlayerTextDrawSetOutline(playerid, pinTextDraws[playerid][12], 0);
    PlayerTextDrawBackgroundColor(playerid, pinTextDraws[playerid][12], 255);
    PlayerTextDrawFont(playerid, pinTextDraws[playerid][12], 4);
    PlayerTextDrawSetProportional(playerid, pinTextDraws[playerid][12], 1);
    PlayerTextDrawSetSelectable(playerid, pinTextDraws[playerid][12], 1);

    pinTextDraws[playerid][13] = CreatePlayerTextDraw(playerid, 258.000, 262.000, "LD_SPAC:white");
    PlayerTextDrawTextSize(playerid, pinTextDraws[playerid][13], 36.000, 37.000);
    PlayerTextDrawAlignment(playerid, pinTextDraws[playerid][13], 1);
    PlayerTextDrawColor(playerid, pinTextDraws[playerid][13], 370549247);
    PlayerTextDrawSetShadow(playerid, pinTextDraws[playerid][13], 0);
    PlayerTextDrawSetOutline(playerid, pinTextDraws[playerid][13], 0);
    PlayerTextDrawBackgroundColor(playerid, pinTextDraws[playerid][13], 255);
    PlayerTextDrawFont(playerid, pinTextDraws[playerid][13], 4);
    PlayerTextDrawSetProportional(playerid, pinTextDraws[playerid][13], 1);
    PlayerTextDrawSetSelectable(playerid, pinTextDraws[playerid][13], 1);

    pinTextDraws[playerid][14] = CreatePlayerTextDraw(playerid, 302.000, 262.000, "LD_SPAC:white");
    PlayerTextDrawTextSize(playerid, pinTextDraws[playerid][14], 36.000, 37.000);
    PlayerTextDrawAlignment(playerid, pinTextDraws[playerid][14], 1);
    PlayerTextDrawColor(playerid, pinTextDraws[playerid][14], 370549247);
    PlayerTextDrawSetShadow(playerid, pinTextDraws[playerid][14], 0);
    PlayerTextDrawSetOutline(playerid, pinTextDraws[playerid][14], 0);
    PlayerTextDrawBackgroundColor(playerid, pinTextDraws[playerid][14], 255);
    PlayerTextDrawFont(playerid, pinTextDraws[playerid][14], 4);
    PlayerTextDrawSetProportional(playerid, pinTextDraws[playerid][14], 1);
    PlayerTextDrawSetSelectable(playerid, pinTextDraws[playerid][14], 1);

    pinTextDraws[playerid][15] = CreatePlayerTextDraw(playerid, 345.000, 262.000, "LD_SPAC:white");
    PlayerTextDrawTextSize(playerid, pinTextDraws[playerid][15], 36.000, 37.000);
    PlayerTextDrawAlignment(playerid, pinTextDraws[playerid][15], 1);
    PlayerTextDrawColor(playerid, pinTextDraws[playerid][15], 370549247);
    PlayerTextDrawSetShadow(playerid, pinTextDraws[playerid][15], 0);
    PlayerTextDrawSetOutline(playerid, pinTextDraws[playerid][15], 0);
    PlayerTextDrawBackgroundColor(playerid, pinTextDraws[playerid][15], 255);
    PlayerTextDrawFont(playerid, pinTextDraws[playerid][15], 4);
    PlayerTextDrawSetProportional(playerid, pinTextDraws[playerid][15], 1);
    PlayerTextDrawSetSelectable(playerid, pinTextDraws[playerid][15], 1);

    pinTextDraws[playerid][16] = CreatePlayerTextDraw(playerid, 258.000, 307.000, "LD_SPAC:white");
    PlayerTextDrawTextSize(playerid, pinTextDraws[playerid][16], 36.000, 37.000);
    PlayerTextDrawAlignment(playerid, pinTextDraws[playerid][16], 1);
    PlayerTextDrawColor(playerid, pinTextDraws[playerid][16], -16776961);
    PlayerTextDrawSetShadow(playerid, pinTextDraws[playerid][16], 0);
    PlayerTextDrawSetOutline(playerid, pinTextDraws[playerid][16], 0);
    PlayerTextDrawBackgroundColor(playerid, pinTextDraws[playerid][16], 255);
    PlayerTextDrawFont(playerid, pinTextDraws[playerid][16], 4);
    PlayerTextDrawSetProportional(playerid, pinTextDraws[playerid][16], 1);
    PlayerTextDrawSetSelectable(playerid, pinTextDraws[playerid][16], 1);

    pinTextDraws[playerid][17] = CreatePlayerTextDraw(playerid, 302.000, 307.000, "LD_SPAC:white");
    PlayerTextDrawTextSize(playerid, pinTextDraws[playerid][17], 36.000, 37.000);
    PlayerTextDrawAlignment(playerid, pinTextDraws[playerid][17], 1);
    PlayerTextDrawColor(playerid, pinTextDraws[playerid][17], 370549247);
    PlayerTextDrawSetShadow(playerid, pinTextDraws[playerid][17], 0);
    PlayerTextDrawSetOutline(playerid, pinTextDraws[playerid][17], 0);
    PlayerTextDrawBackgroundColor(playerid, pinTextDraws[playerid][17], 255);
    PlayerTextDrawFont(playerid, pinTextDraws[playerid][17], 4);
    PlayerTextDrawSetProportional(playerid, pinTextDraws[playerid][17], 1);
    PlayerTextDrawSetSelectable(playerid, pinTextDraws[playerid][17], 1);

    pinTextDraws[playerid][18] = CreatePlayerTextDraw(playerid, 345.000, 307.000, "LD_SPAC:white");
    PlayerTextDrawTextSize(playerid, pinTextDraws[playerid][18], 36.000, 37.000);
    PlayerTextDrawAlignment(playerid, pinTextDraws[playerid][18], 1);
    PlayerTextDrawColor(playerid, pinTextDraws[playerid][18], 852308735);
    PlayerTextDrawSetShadow(playerid, pinTextDraws[playerid][18], 0);
    PlayerTextDrawSetOutline(playerid, pinTextDraws[playerid][18], 0);
    PlayerTextDrawBackgroundColor(playerid, pinTextDraws[playerid][18], 255);
    PlayerTextDrawFont(playerid, pinTextDraws[playerid][18], 4);
    PlayerTextDrawSetProportional(playerid, pinTextDraws[playerid][18], 1);
    PlayerTextDrawSetSelectable(playerid, pinTextDraws[playerid][18], 1);

    pinTextDraws[playerid][19] = CreatePlayerTextDraw(playerid, 294.000, 145.000, "");
    PlayerTextDrawLetterSize(playerid, pinTextDraws[playerid][19], 0.300, 1.500);
    PlayerTextDrawAlignment(playerid, pinTextDraws[playerid][19], 1);
    PlayerTextDrawColor(playerid, pinTextDraws[playerid][19], 775898623);
    PlayerTextDrawSetShadow(playerid, pinTextDraws[playerid][19], 0);
    PlayerTextDrawSetOutline(playerid, pinTextDraws[playerid][19], 0);
    PlayerTextDrawBackgroundColor(playerid, pinTextDraws[playerid][19], 150);
    PlayerTextDrawFont(playerid, pinTextDraws[playerid][19], 2);
    PlayerTextDrawSetProportional(playerid, pinTextDraws[playerid][19], 1);

    pinTextDraws[playerid][20] = CreatePlayerTextDraw(playerid, 274.000, 185.000, "1");
    PlayerTextDrawLetterSize(playerid, pinTextDraws[playerid][20], 0.300, 1.500);
    PlayerTextDrawAlignment(playerid, pinTextDraws[playerid][20], 1);
    PlayerTextDrawColor(playerid, pinTextDraws[playerid][20], -1);
    PlayerTextDrawSetShadow(playerid, pinTextDraws[playerid][20], 0);
    PlayerTextDrawSetOutline(playerid, pinTextDraws[playerid][20], 0);
    PlayerTextDrawBackgroundColor(playerid, pinTextDraws[playerid][20], 150);
    PlayerTextDrawFont(playerid, pinTextDraws[playerid][20], 2);
    PlayerTextDrawSetProportional(playerid, pinTextDraws[playerid][20], 1);

    pinTextDraws[playerid][21] = CreatePlayerTextDraw(playerid, 316.000, 185.000, "2");
    PlayerTextDrawLetterSize(playerid, pinTextDraws[playerid][21], 0.300, 1.500);
    PlayerTextDrawAlignment(playerid, pinTextDraws[playerid][21], 1);
    PlayerTextDrawColor(playerid, pinTextDraws[playerid][21], -1);
    PlayerTextDrawSetShadow(playerid, pinTextDraws[playerid][21], 0);
    PlayerTextDrawSetOutline(playerid, pinTextDraws[playerid][21], 0);
    PlayerTextDrawBackgroundColor(playerid, pinTextDraws[playerid][21], 150);
    PlayerTextDrawFont(playerid, pinTextDraws[playerid][21], 2);
    PlayerTextDrawSetProportional(playerid, pinTextDraws[playerid][21], 1);

    pinTextDraws[playerid][22] = CreatePlayerTextDraw(playerid, 360.000, 185.000, "3");
    PlayerTextDrawLetterSize(playerid, pinTextDraws[playerid][22], 0.300, 1.500);
    PlayerTextDrawAlignment(playerid, pinTextDraws[playerid][22], 1);
    PlayerTextDrawColor(playerid, pinTextDraws[playerid][22], -1);
    PlayerTextDrawSetShadow(playerid, pinTextDraws[playerid][22], 0);
    PlayerTextDrawSetOutline(playerid, pinTextDraws[playerid][22], 0);
    PlayerTextDrawBackgroundColor(playerid, pinTextDraws[playerid][22], 150);
    PlayerTextDrawFont(playerid, pinTextDraws[playerid][22], 2);
    PlayerTextDrawSetProportional(playerid, pinTextDraws[playerid][22], 1);

    pinTextDraws[playerid][23] = CreatePlayerTextDraw(playerid, 272.000, 229.000, "4");
    PlayerTextDrawLetterSize(playerid, pinTextDraws[playerid][23], 0.300, 1.500);
    PlayerTextDrawAlignment(playerid, pinTextDraws[playerid][23], 1);
    PlayerTextDrawColor(playerid, pinTextDraws[playerid][23], -1);
    PlayerTextDrawSetShadow(playerid, pinTextDraws[playerid][23], 0);
    PlayerTextDrawSetOutline(playerid, pinTextDraws[playerid][23], 0);
    PlayerTextDrawBackgroundColor(playerid, pinTextDraws[playerid][23], 150);
    PlayerTextDrawFont(playerid, pinTextDraws[playerid][23], 2);
    PlayerTextDrawSetProportional(playerid, pinTextDraws[playerid][23], 1);

    pinTextDraws[playerid][24] = CreatePlayerTextDraw(playerid, 316.000, 229.000, "5");
    PlayerTextDrawLetterSize(playerid, pinTextDraws[playerid][24], 0.300, 1.500);
    PlayerTextDrawAlignment(playerid, pinTextDraws[playerid][24], 1);
    PlayerTextDrawColor(playerid, pinTextDraws[playerid][24], -1);
    PlayerTextDrawSetShadow(playerid, pinTextDraws[playerid][24], 0);
    PlayerTextDrawSetOutline(playerid, pinTextDraws[playerid][24], 0);
    PlayerTextDrawBackgroundColor(playerid, pinTextDraws[playerid][24], 150);
    PlayerTextDrawFont(playerid, pinTextDraws[playerid][24], 2);
    PlayerTextDrawSetProportional(playerid, pinTextDraws[playerid][24], 1);

    pinTextDraws[playerid][25] = CreatePlayerTextDraw(playerid, 359.000, 229.000, "6");
    PlayerTextDrawLetterSize(playerid, pinTextDraws[playerid][25], 0.300, 1.500);
    PlayerTextDrawAlignment(playerid, pinTextDraws[playerid][25], 1);
    PlayerTextDrawColor(playerid, pinTextDraws[playerid][25], -1);
    PlayerTextDrawSetShadow(playerid, pinTextDraws[playerid][25], 0);
    PlayerTextDrawSetOutline(playerid, pinTextDraws[playerid][25], 0);
    PlayerTextDrawBackgroundColor(playerid, pinTextDraws[playerid][25], 150);
    PlayerTextDrawFont(playerid, pinTextDraws[playerid][25], 2);
    PlayerTextDrawSetProportional(playerid, pinTextDraws[playerid][25], 1);

    pinTextDraws[playerid][26] = CreatePlayerTextDraw(playerid, 272.000, 273.000, "7");
    PlayerTextDrawLetterSize(playerid, pinTextDraws[playerid][26], 0.300, 1.500);
    PlayerTextDrawAlignment(playerid, pinTextDraws[playerid][26], 1);
    PlayerTextDrawColor(playerid, pinTextDraws[playerid][26], -1);
    PlayerTextDrawSetShadow(playerid, pinTextDraws[playerid][26], 0);
    PlayerTextDrawSetOutline(playerid, pinTextDraws[playerid][26], 0);
    PlayerTextDrawBackgroundColor(playerid, pinTextDraws[playerid][26], 150);
    PlayerTextDrawFont(playerid, pinTextDraws[playerid][26], 2);
    PlayerTextDrawSetProportional(playerid, pinTextDraws[playerid][26], 1);

    pinTextDraws[playerid][27] = CreatePlayerTextDraw(playerid, 317.000, 273.000, "8");
    PlayerTextDrawLetterSize(playerid, pinTextDraws[playerid][27], 0.300, 1.500);
    PlayerTextDrawAlignment(playerid, pinTextDraws[playerid][27], 1);
    PlayerTextDrawColor(playerid, pinTextDraws[playerid][27], -1);
    PlayerTextDrawSetShadow(playerid, pinTextDraws[playerid][27], 0);
    PlayerTextDrawSetOutline(playerid, pinTextDraws[playerid][27], 0);
    PlayerTextDrawBackgroundColor(playerid, pinTextDraws[playerid][27], 150);
    PlayerTextDrawFont(playerid, pinTextDraws[playerid][27], 2);
    PlayerTextDrawSetProportional(playerid, pinTextDraws[playerid][27], 1);

    pinTextDraws[playerid][28] = CreatePlayerTextDraw(playerid, 358.000, 273.000, "9");
    PlayerTextDrawLetterSize(playerid, pinTextDraws[playerid][28], 0.300, 1.500);
    PlayerTextDrawAlignment(playerid, pinTextDraws[playerid][28], 1);
    PlayerTextDrawColor(playerid, pinTextDraws[playerid][28], -1);
    PlayerTextDrawSetShadow(playerid, pinTextDraws[playerid][28], 0);
    PlayerTextDrawSetOutline(playerid, pinTextDraws[playerid][28], 0);
    PlayerTextDrawBackgroundColor(playerid, pinTextDraws[playerid][28], 150);
    PlayerTextDrawFont(playerid, pinTextDraws[playerid][28], 2);
    PlayerTextDrawSetProportional(playerid, pinTextDraws[playerid][28], 1);

    pinTextDraws[playerid][29] = CreatePlayerTextDraw(playerid, 317.000, 318.000, "0");
    PlayerTextDrawLetterSize(playerid, pinTextDraws[playerid][29], 0.300, 1.500);
    PlayerTextDrawAlignment(playerid, pinTextDraws[playerid][29], 1);
    PlayerTextDrawColor(playerid, pinTextDraws[playerid][29], -1);
    PlayerTextDrawSetShadow(playerid, pinTextDraws[playerid][29], 0);
    PlayerTextDrawSetOutline(playerid, pinTextDraws[playerid][29], 0);
    PlayerTextDrawBackgroundColor(playerid, pinTextDraws[playerid][29], 150);
    PlayerTextDrawFont(playerid, pinTextDraws[playerid][29], 2);
    PlayerTextDrawSetProportional(playerid, pinTextDraws[playerid][29], 1);

    pinTextDraws[playerid][30] = CreatePlayerTextDraw(playerid, 265.000, 320.000, "clear");
    PlayerTextDrawLetterSize(playerid, pinTextDraws[playerid][30], 0.180, 1.199);
    PlayerTextDrawAlignment(playerid, pinTextDraws[playerid][30], 1);
    PlayerTextDrawColor(playerid, pinTextDraws[playerid][30], -1);
    PlayerTextDrawSetShadow(playerid, pinTextDraws[playerid][30], 0);
    PlayerTextDrawSetOutline(playerid, pinTextDraws[playerid][30], 0);
    PlayerTextDrawBackgroundColor(playerid, pinTextDraws[playerid][30], 150);
    PlayerTextDrawFont(playerid, pinTextDraws[playerid][30], 2);
    PlayerTextDrawSetProportional(playerid, pinTextDraws[playerid][30], 1);

    pinTextDraws[playerid][31] = CreatePlayerTextDraw(playerid, 363.000, 320.000, "confirm");
    PlayerTextDrawLetterSize(playerid, pinTextDraws[playerid][31], 0.180, 1.199);
    PlayerTextDrawAlignment(playerid, pinTextDraws[playerid][31], 2);
    PlayerTextDrawColor(playerid, pinTextDraws[playerid][31], -1);
    PlayerTextDrawSetShadow(playerid, pinTextDraws[playerid][31], 0);
    PlayerTextDrawSetOutline(playerid, pinTextDraws[playerid][31], 0);
    PlayerTextDrawBackgroundColor(playerid, pinTextDraws[playerid][31], 150);
    PlayerTextDrawFont(playerid, pinTextDraws[playerid][31], 2);
    PlayerTextDrawSetProportional(playerid, pinTextDraws[playerid][31], 1);

    pinTextDraws[playerid][32] = CreatePlayerTextDraw(playerid, 344.000, 347.000, "LD_BEAT:chit");
    PlayerTextDrawTextSize(playerid, pinTextDraws[playerid][32], 9.000, 11.000);
    PlayerTextDrawAlignment(playerid, pinTextDraws[playerid][32], 1);
    PlayerTextDrawColor(playerid, pinTextDraws[playerid][32], -1);
    PlayerTextDrawSetShadow(playerid, pinTextDraws[playerid][32], 0);
    PlayerTextDrawSetOutline(playerid, pinTextDraws[playerid][32], 0);
    PlayerTextDrawBackgroundColor(playerid, pinTextDraws[playerid][32], 255);
    PlayerTextDrawFont(playerid, pinTextDraws[playerid][32], 4);
    PlayerTextDrawSetProportional(playerid, pinTextDraws[playerid][32], 1);

    pinTextDraws[playerid][33] = CreatePlayerTextDraw(playerid, 345.000, 348.000, "LD_BEAT:chit");
    PlayerTextDrawTextSize(playerid, pinTextDraws[playerid][33], 7.000, 9.000);
    PlayerTextDrawAlignment(playerid, pinTextDraws[playerid][33], 1);
    PlayerTextDrawColor(playerid, pinTextDraws[playerid][33], 33687807);
    PlayerTextDrawSetShadow(playerid, pinTextDraws[playerid][33], 0);
    PlayerTextDrawSetOutline(playerid, pinTextDraws[playerid][33], 0);
    PlayerTextDrawBackgroundColor(playerid, pinTextDraws[playerid][33], 255);
    PlayerTextDrawFont(playerid, pinTextDraws[playerid][33], 4);
    PlayerTextDrawSetProportional(playerid, pinTextDraws[playerid][33], 1);

    pinTextDraws[playerid][34] = CreatePlayerTextDraw(playerid, 348.000, 350.000, "c");
    PlayerTextDrawLetterSize(playerid, pinTextDraws[playerid][34], 0.070, 0.599);
    PlayerTextDrawAlignment(playerid, pinTextDraws[playerid][34], 1);
    PlayerTextDrawColor(playerid, pinTextDraws[playerid][34], -1);
    PlayerTextDrawSetShadow(playerid, pinTextDraws[playerid][34], 0);
    PlayerTextDrawSetOutline(playerid, pinTextDraws[playerid][34], 0);
    PlayerTextDrawBackgroundColor(playerid, pinTextDraws[playerid][34], 150);
    PlayerTextDrawFont(playerid, pinTextDraws[playerid][34], 2);
    PlayerTextDrawSetProportional(playerid, pinTextDraws[playerid][34], 1);
}