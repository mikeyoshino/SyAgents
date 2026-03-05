using Microsoft.Data.SqlClient;
using Microsoft.Extensions.DependencyInjection;
using Microsoft.Extensions.Hosting;
using ModelContextProtocol.Server;
using System.ComponentModel;
using System.Text;

var builder = Host.CreateApplicationBuilder(args);

builder.Services
    .AddMcpServer()
    .WithStdioServerTransport()
    .WithToolsFromAssembly();

var app = builder.Build();
await app.RunAsync();

[McpServerToolType]
public static class DbSchemaTools
{
    [McpServerTool, Description("List all tables in a SQL Server database")]
    public static async Task<string> ListTables(string connectionString)
    {
        const string query = @"
            SELECT TABLE_SCHEMA, TABLE_NAME
            FROM INFORMATION_SCHEMA.TABLES
            WHERE TABLE_TYPE = 'BASE TABLE'
            ORDER BY TABLE_SCHEMA, TABLE_NAME";

        return await ExecuteQuery(connectionString, query);
    }

    [McpServerTool, Description("Get column details for a specific table")]
    public static async Task<string> GetTableSchema(string connectionString, string tableName)
    {
        const string query = @"
            SELECT COLUMN_NAME, DATA_TYPE, IS_NULLABLE, CHARACTER_MAXIMUM_LENGTH,
                   COLUMN_DEFAULT
            FROM INFORMATION_SCHEMA.COLUMNS
            WHERE TABLE_NAME = @TableName
            ORDER BY ORDINAL_POSITION";

        return await ExecuteQuery(connectionString, query, ("@TableName", tableName));
    }

    [McpServerTool, Description("List all stored procedures in a database")]
    public static async Task<string> ListStoredProcedures(string connectionString)
    {
        const string query = @"
            SELECT ROUTINE_SCHEMA, ROUTINE_NAME, CREATED, LAST_ALTERED
            FROM INFORMATION_SCHEMA.ROUTINES
            WHERE ROUTINE_TYPE = 'PROCEDURE'
            ORDER BY ROUTINE_SCHEMA, ROUTINE_NAME";

        return await ExecuteQuery(connectionString, query);
    }

    private static async Task<string> ExecuteQuery(
        string connectionString,
        string query,
        params (string name, object value)[] parameters)
    {
        try
        {
            await using var connection = new SqlConnection(connectionString);
            await connection.OpenAsync();

            await using var command = new SqlCommand(query, connection);
            foreach (var (name, value) in parameters)
                command.Parameters.AddWithValue(name, value);

            await using var reader = await command.ExecuteReaderAsync();
            var sb = new StringBuilder();

            for (int i = 0; i < reader.FieldCount; i++)
            {
                if (i > 0) sb.Append(" | ");
                sb.Append(reader.GetName(i));
            }
            sb.AppendLine();
            sb.AppendLine(new string('-', 80));

            while (await reader.ReadAsync())
            {
                for (int i = 0; i < reader.FieldCount; i++)
                {
                    if (i > 0) sb.Append(" | ");
                    sb.Append(reader.IsDBNull(i) ? "NULL" : reader.GetValue(i));
                }
                sb.AppendLine();
            }

            return sb.Length == 0 ? "No results." : sb.ToString();
        }
        catch (Exception ex)
        {
            return $"Error: {ex.Message}";
        }
    }
}
