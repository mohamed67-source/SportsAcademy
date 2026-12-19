# Sports Academy (C# ASP.NET Core Razor Pages + SQL Server)

## Run it
1. In SSMS run `sql/01_Schema.sql`, then `sql/02_SeedData.sql`.
2. Check the connection string in `appsettings.json` (default: local SQL Server, Windows auth).
3. In a terminal inside this folder: `dotnet run`, then open the URL shown.
4. Log in with a seeded account, for example `admin_kareem` / `Adm@2026#91`.

## Screens by member
- Member 1: Login, Sign up, Change password, Members, Facilities, Report 1
- Member 2: Sports, Coaches, Assign Coach, Ranks, Report 2
- Member 3: Plans, Enroll, Subscribe, Payments (record + history), Report 3
- Member 4: Timetable, Sessions, Attendance, Progress, Report 4

## Backup (doc step 7)
BACKUP DATABASE SportsAcademy TO DISK = 'C:\Backup\SportsAcademy.bak' WITH INIT;
