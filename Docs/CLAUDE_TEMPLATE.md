# CLAUDE.md — Project Rules for AI Agents

> Copy this file to your project root and rename it to `CLAUDE.md`.
> Customize the sections below for your specific project.

## Project Overview
- **Name**: [Your Project Name]
- **Type**: .NET 8 Web API / Worker Service / Blazor App
- **Solution File**: `./YourSolution.sln`

## Architecture
- Clean Architecture with 4 layers: Domain, Application, Infrastructure, Presentation
- CQRS via MediatR — Commands for writes, Queries for reads
- FluentValidation for all input validation
- Entity Framework Core for data access

## Coding Conventions
- C# naming: PascalCase public, _camelCase private fields
- One class per file, file name matches class name
- Async all the way, suffix with `Async`
- Use records for DTOs and value objects
- XML doc comments on all public API endpoints

## Testing Requirements
- xUnit + FluentAssertions for all tests
- Test naming: `MethodName_Scenario_ExpectedResult`
- Arrange-Act-Assert pattern
- Integration tests use Testcontainers

## Forbidden Actions
- Do not add NuGet packages without team approval
- Do not modify CI/CD configuration without DevOps review
- Do not commit secrets, connection strings, or API keys
- Do not use `DateTime.Now` — use `IDateTimeProvider`
- Do not write raw SQL unless perf-justified and documented

## Project-Specific Notes
<!-- Add your project-specific instructions here -->
