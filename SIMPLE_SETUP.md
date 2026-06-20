# Simple macOS Setup

This setup runs the bot on your Mac and uses the official ChronoDivide browser client for the human player.

## What You Need

- macOS.
- Node.js 14 with npm.
- A legal Red Alert 2 or Yuri's Revenge game folder containing `.mix` files.
- Two ChronoDivide accounts:
  - one account for you,
  - one separate account for the bot.

Do not put passwords or Red Alert 2 game files into Git. The private `.env` file is ignored by this repository.

## First-Time Setup

1. Double-click `Setup_RA2_Bot.command`.
2. Enter the bot ChronoDivide username and password.
3. Enter your human ChronoDivide username.
4. Keep the default server unless you know you need another one:
   `wss://gserv-sea1.chronodivide.com`
5. Keep the default browser client unless you know you need another one:
   `https://game.chronodivide.com/`
6. Drag your Red Alert 2 game folder into the Terminal window when asked.

The setup assistant creates a private `.env` file.

## Start

Double-click `Start_RA2_Bot.command`.

The launcher will:

- check Node.js and npm,
- install dependencies if needed,
- build the bot if needed,
- validate `.env`,
- open the configured ChronoDivide browser client,
- start the bot in online mode.

Log in to the browser as your human player account.

The bot API currently prints a match link and may ask you to press Enter before it creates the game. If that prompt appears, make sure the browser is logged in first, then press Return in the bot Terminal window. The launcher watches for the match link and opens it automatically.

## Stop

Double-click `Stop_RA2_Bot.command`.

You can also stop the bot by closing the Terminal window that was opened by `Start_RA2_Bot.command`.

## Manual Steps That Still Remain

- You must create the two ChronoDivide accounts yourself.
- You must provide your own legal Red Alert 2 / Yuri's Revenge files.
- You must log in to the browser client as the human account.
- If `@chronodivide/game-api` asks for Enter before game creation, you must press Return after the browser is logged in. This prompt is inside the upstream API; the launcher cannot safely skip it without risking a game that the human player misses.

## Common Problems

`Node.js was not found` or `This bot requires Node.js 14`

Install Node.js 14, then double-click `Start_RA2_Bot.command` again.

`MIX_DIR does not contain any .mix files`

Run `Setup_RA2_Bot.command` again and choose the folder that contains your Red Alert 2 game files.

`The bot username and human username must be two different ChronoDivide accounts`

Run `Setup_RA2_Bot.command` again and use a separate account for the bot.
