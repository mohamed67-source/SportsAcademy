using Microsoft.AspNetCore.Mvc.Rendering;
using Microsoft.Data.SqlClient;

// Simple SQL helper: plain SQL, no ORM.
public static class Db
{
    public static string ConnectionString = "";

    static object V(object v) => v is string s && s.Trim().Length == 0 ? DBNull.Value : (v ?? DBNull.Value);

    static SqlCommand Cmd(SqlConnection con, string sql, (string Name, object Value)[] ps)
    {
        var cmd = new SqlCommand(sql, con);
        foreach (var p in ps) cmd.Parameters.AddWithValue(p.Name, V(p.Value));
        return cmd;
    }

    public static List<Dictionary<string, object>> Query(string sql, params (string Name, object Value)[] ps)
    {
        var rows = new List<Dictionary<string, object>>();
        using var con = new SqlConnection(ConnectionString);
        con.Open();
        using var cmd = Cmd(con, sql, ps);
        using var r = cmd.ExecuteReader();
        while (r.Read())
        {
            var row = new Dictionary<string, object>();
            for (int i = 0; i < r.FieldCount; i++)
                row[r.GetName(i)] = r.IsDBNull(i) ? null : r.GetValue(i);
            rows.Add(row);
        }
        return rows;
    }

    public static int Exec(string sql, params (string Name, object Value)[] ps)
    {
        using var con = new SqlConnection(ConnectionString);
        con.Open();
        using var cmd = Cmd(con, sql, ps);
        return cmd.ExecuteNonQuery();
    }

    // Dropdown: first column = value, second column = shown name
    public static List<SelectListItem> Options(string sql, params (string Name, object Value)[] ps) =>
        Query(sql, ps).Select(r =>
        {
            var v = r.Values.ToArray();
            return new SelectListItem(v[1]?.ToString(), v[0]?.ToString());
        }).ToList();
}
