var builder = WebApplication.CreateBuilder(args);
builder.Services.AddRazorPages();
builder.Services.AddDistributedMemoryCache();
builder.Services.AddSession(o => o.IdleTimeout = TimeSpan.FromHours(4));

var app = builder.Build();
Db.ConnectionString = builder.Configuration.GetConnectionString("Default");

app.UseSession();
app.Use(async (ctx, next) =>
{
    var path = ctx.Request.Path.Value ?? "";
    if (!path.StartsWith("/Account") && ctx.Session.GetInt32("UserId") == null)
    {
        ctx.Response.Redirect("/Account/Login");
        return;
    }
    await next();
});
app.MapRazorPages();
app.Run();
