# COM Hijacking Example

## Intro

**COM Hijacking** is a persistence and code execution technique in which an attacker overrides the registration of an existing Component Object Model (COM) server. Normally, a COM server is implemented in a **DLL** (Dynamic-Link Library) that provides functionality to Windows or third-party applications. By manipulating the Windows Registry, an attacker can replace the legitimate COM server reference with a malicious one.

The key to this technique lies in the way the Windows COM subsystem resolves object requests. When an application attempts to instantiate a COM object, the system first checks for COM server definitions in the **current user’s registry hive** (`HKEY_CURRENT_USER`, HKCU). If no user-specific definition is found, only then does Windows fall back to the system-wide configuration (`HKEY_LOCAL_MACHINE`, HKLM). This order of precedence creates a **privilege boundary bypass**: even without administrative rights, an attacker can register a malicious COM object under HKCU and take precedence over the legitimate system-level entry.

Once the malicious COM server is registered, execution depends on how and when the hijacked object is triggered. In practice, there are two main scenarios:

1. **Automatic Invocation by Windows**
   Some COM objects are consumed internally by the Windows operating system or by background services. Hijacking these can guarantee code execution automatically, although the timing may be nondeterministic (e.g., triggered at login, when opening Explorer, or when certain scheduled tasks run).

2. **On-Demand Invocation by Applications**
   Other COM objects are only instantiated when a specific program, command, or user action occurs. In this case, the attacker must anticipate or force the victim to run the application that depends on the hijacked object.


## Example

In this directory, you’ll find a demonstration of COM Hijacking using a simple proof-of-concept.

The example targets the WBEM Locator COM server, identified by the CLSID: 

```
{4590F811-1D3A-11D0-891F-00AA004B2E24}
```

The attack setup follows these steps:

1. Compile a template malicious DLL.
2. Place the DLL at a chosen location on the system.
3. Modify the Registry to redirect the targeted COM server to your DLL.
4. Trigger the hijacked COM object to achieve execution.

For convenience:

- Use `build.ps1` to compile and prepare the DLL for testing.
- Use `test.ps1` for a quick run of the hijack without manual steps.

**Important**:

Always execute these scripts under a low-privileged (non-administrator) user account. The technique relies on the HKCU hive and does not require elevated rights.

If the WBEM Locator CLSID does not behave as expected in your environment, you can try an alternative known target:

```
{4234D49B-0245-4DF3-B780-3893943456E1}
```

## More Info

- [My outdated list of COM Hijacking candidate CLSIDs](https://gist.github.com/mgeeky/7d2f8363f5e8961daa51b56869101a8a)
- [DLL Hijack by Proxying](https://github.com/tothi/dll-hijack-by-proxying)
