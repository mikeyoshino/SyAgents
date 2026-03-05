using Microsoft.Extensions.DependencyInjection;
using Microsoft.Extensions.Hosting;
using ModelContextProtocol.Server;
using System.ComponentModel;
using System.Diagnostics;

var builder = Host.CreateApplicationBuilder(args);

builder.Services
    .AddMcpServer()
    .WithStdioServerTransport()
    .WithToolsFromAssembly();

var app = builder.Build();
await app.RunAsync();

[McpServerToolType]
public static class DotNetTools
{
    [McpServerTool, Description("Find all .sln files in the given directory tree")]
    public static async Task<string> FindSolutions(string rootPath)
    {
        if (!Directory.Exists(rootPath))
            return $"Error: Directory '{rootPath}' does not exist.";

        var solutions = Directory.GetFiles(rootPath, "*.sln", SearchOption.AllDirectories);
        return solutions.Length == 0
            ? "No .sln files found."
            : string.Join("\n", solutions);
    }

    [McpServerTool, Description("Run 'dotnet build' on a project or solution and return the output")]
    public static async Task<string> BuildProject(string projectPath)
    {
        return await RunDotNetCommand("build", projectPath);
    }

    [McpServerTool, Description("Run 'dotnet test' on a project or solution and return the output")]
    public static async Task<string> RunTests(string projectPath)
    {
        return await RunDotNetCommand("test", projectPath);
    }

    [McpServerTool, Description("List all projects in a solution file")]
    public static async Task<string> ListProjects(string solutionPath)
    {
        if (!File.Exists(solutionPath))
            return $"Error: Solution file '{solutionPath}' does not exist.";

        return await RunDotNetCommand("sln", $"{solutionPath} list");
    }

    private static async Task<string> RunDotNetCommand(string command, string arguments)
    {
        try
        {
            var psi = new ProcessStartInfo
            {
                FileName = "dotnet",
                Arguments = $"{command} {arguments}",
                RedirectStandardOutput = true,
                RedirectStandardError = true,
                UseShellExecute = false,
                CreateNoWindow = true
            };

            using var process = Process.Start(psi);
            if (process == null)
                return "Error: Failed to start dotnet process.";

            var output = await process.StandardOutput.ReadToEndAsync();
            var error = await process.StandardError.ReadToEndAsync();
            await process.WaitForExitAsync();

            var result = output;
            if (!string.IsNullOrWhiteSpace(error))
                result += $"\n--- Errors ---\n{error}";

            return result;
        }
        catch (Exception ex)
        {
            return $"Error running 'dotnet {command}': {ex.Message}";
        }
    }
}
