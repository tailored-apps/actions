using System;
using System.Reflection;

// "<version of the module> <VERSION of the image>"
Console.WriteLine(Assembly.GetExecutingAssembly().GetCustomAttribute<AssemblyInformationalVersionAttribute>()!.InformationalVersion
    + " " + Environment.GetEnvironmentVariable("VERSION"));
