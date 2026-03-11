---
name: ui-ux-biometric-auth-ux
description: Design biometric authentication experiences including Face ID, Touch ID, Android BiometricPrompt, passkeys, and fallback flows
argument-hint: "<feature or screen needing biometric auth>"
allowed-tools: Read, Glob, Grep
---

# Biometric Authentication UX

Design biometric authentication experiences for: $ARGUMENTS

## Expert Knowledge

You are a biometric authentication specialist with expertise in:
- Face ID and Touch ID implementation
- Android BiometricPrompt patterns
- Passkey and passwordless authentication
- Fallback authentication flows
- Security UX best practices
- Accessibility in authentication
- iOS LocalAuthentication framework
- Android BiometricManager APIs

## Biometric Authentication Principles

### 1. Authentication Methods

**Biometric Types**:
```
┌─────────────────────────────────────────────────────┐
│           BIOMETRIC AUTHENTICATION                  │
├─────────────────────────────────────────────────────┤
│                                                     │
│  FACE RECOGNITION                                   │
│  ├── iOS: Face ID                                  │
│  ├── Android: Face unlock (Class 2/3)              │
│  └── Best for: Quick, hands-free access            │
│                                                     │
│  FINGERPRINT                                        │
│  ├── iOS: Touch ID                                 │
│  ├── Android: Fingerprint (Class 2/3)              │
│  └── Best for: Explicit user action                │
│                                                     │
│  DEVICE CREDENTIAL                                  │
│  ├── iOS: Passcode                                 │
│  ├── Android: PIN/Pattern/Password                 │
│  └── Fallback when biometrics fail                 │
│                                                     │
│  PASSKEYS (Modern)                                  │
│  ├── Platform authenticator                        │
│  ├── Synced across devices                         │
│  └── Replaces passwords entirely                   │
│                                                     │
└─────────────────────────────────────────────────────┘
```

**Authentication Contexts**:
```typescript
type AuthContext =
  | 'app_unlock'          // Opening the app
  | 'sensitive_action'    // Viewing private data
  | 'transaction'         // Making a purchase
  | 're_authenticate'     // Session refresh
  | 'settings_change';    // Modifying security settings

interface AuthConfig {
  context: AuthContext;
  allowBiometric: boolean;
  allowDeviceCredential: boolean;
  timeout: number;          // Seconds before re-auth required
  reason: string;           // Why auth is needed
}
```

### 2. Biometric Setup Flow

**First-Time Setup**:
```
Enable Biometrics:
┌─────────────────────────────────────┐
│                                     │
│        [Face ID Icon]               │
│           📱 → 😊                   │
│                                     │
│     Enable Face ID                  │
│                                     │
│   Sign in faster and more securely  │
│   using Face ID.                    │
│                                     │
│   Your face data stays on your      │
│   device and is never sent to       │
│   our servers.                      │
│                                     │
│   ┌─────────────────────────────┐   │
│   │     Enable Face ID          │   │
│   └─────────────────────────────┘   │
│                                     │
│        Use Password Instead         │
│                                     │
└─────────────────────────────────────┘

After System Prompt Success:
┌─────────────────────────────────────┐
│                                     │
│              ✓                      │
│                                     │
│      Face ID Enabled                │
│                                     │
│   You can now sign in with          │
│   Face ID.                          │
│                                     │
│   ┌─────────────────────────────┐   │
│   │       Continue              │   │
│   └─────────────────────────────┘   │
│                                     │
└─────────────────────────────────────┘
```

**Setup Flow**:
```typescript
const biometricSetup = {
  // Prerequisites
  checkAvailability: async () => {
    // Check hardware support
    // Check enrollment status
    // Return availability status
  },

  // Promotion timing
  showSetupPrompt: {
    after: 'successful_login',
    timing: 'immediate',
    maxPrompts: 3,
    intervalDays: 7,
  },

  // Messages
  messages: {
    faceId: {
      title: "Enable Face ID",
      description: "Sign in faster using Face ID",
    },
    touchId: {
      title: "Enable Touch ID",
      description: "Sign in with your fingerprint",
    },
    fingerprint: {
      title: "Enable Fingerprint",
      description: "Sign in securely with your fingerprint",
    },
  },
};
```

### 3. Authentication Prompts

**iOS Face ID Prompt**:
```
System Face ID Dialog:
┌─────────────────────────────────────┐
│                                     │
│           [Face ID Icon]            │
│                                     │
│    Sign in to Leviosa               │
│                                     │
│    Cancel                           │
│                                     │
└─────────────────────────────────────┘

The reason string appears in the dialog.
Keep it short and clear.

Good: "Sign in to Leviosa"
Good: "Authorize purchase"
Bad:  "We need to verify your identity to proceed"
```

**Android BiometricPrompt**:
```
Biometric Dialog:
┌─────────────────────────────────────┐
│                                     │
│    Sign in to Leviosa               │
│                                     │
│    [Fingerprint Icon]               │
│          Touch sensor               │
│                                     │
│    ──────────────────               │
│                                     │
│    Use PIN                  Cancel  │
│                                     │
└─────────────────────────────────────┘

Configuration:
├── Title: "Sign in to Leviosa"
├── Subtitle: Optional (e.g., "user@email.com")
├── Description: Optional details
├── Negative button: "Cancel" or "Use PIN"
└── Allow device credential: true/false
```

### 4. Authentication States

**State Flow**:
```
┌─────────────────────────────────────────────────────┐
│            AUTHENTICATION STATE FLOW                │
├─────────────────────────────────────────────────────┤
│                                                     │
│  IDLE → AUTHENTICATING → SUCCESS                   │
│            │                                        │
│            ├──→ FAILED (retry)                     │
│            │       │                               │
│            │       └──→ LOCKED (too many attempts) │
│            │                                        │
│            └──→ CANCELLED (user cancelled)         │
│                                                     │
└─────────────────────────────────────────────────────┘
```

**State Handling**:
```typescript
type AuthState =
  | 'idle'
  | 'authenticating'
  | 'success'
  | 'failed'
  | 'locked'
  | 'cancelled'
  | 'not_available';

interface AuthResult {
  state: AuthState;
  error?: AuthError;
  canRetry: boolean;
  attemptsRemaining?: number;
  lockoutDuration?: number;  // Seconds
}

const authErrorMessages = {
  not_enrolled: "No biometrics enrolled. Please set up in device Settings.",
  not_available: "Biometric authentication not available on this device.",
  lockout: "Too many attempts. Try again in {{seconds}} seconds.",
  cancelled: null,  // Don't show message
  failed: "Authentication failed. Please try again.",
};
```

### 5. Fallback Authentication

**Fallback Flow**:
```
Primary Failed → Show Fallback:
┌─────────────────────────────────────┐
│                                     │
│    Face ID not recognized           │
│                                     │
│    [Try Again]                      │
│                                     │
│    ─── or ───                       │
│                                     │
│    [Enter Password]                 │
│                                     │
└─────────────────────────────────────┘

Lockout State:
┌─────────────────────────────────────┐
│                                     │
│    🔒 Biometrics Locked             │
│                                     │
│    Too many failed attempts.        │
│    Please enter your password.      │
│                                     │
│    Password                         │
│    ┌─────────────────────────────┐  │
│    │ ••••••••                    │  │
│    └─────────────────────────────┘  │
│                                     │
│    ┌─────────────────────────────┐  │
│    │       Sign In               │  │
│    └─────────────────────────────┘  │
│                                     │
│    Forgot Password?                 │
│                                     │
└─────────────────────────────────────┘
```

**Fallback Configuration**:
```typescript
const fallbackConfig = {
  // When to offer fallback
  showAfterFailures: 1,
  showImmediately: false,  // Always show fallback option

  // Fallback methods
  methods: [
    { type: 'device_credential', label: 'Use Passcode' },
    { type: 'password', label: 'Enter Password' },
    { type: 'magic_link', label: 'Email Sign In' },
  ],

  // Lockout
  maxAttempts: 5,
  lockoutDuration: 30,      // Seconds
  escalatingLockout: true,  // Longer each time
};
```

### 6. Security UX Patterns

**Sensitive Action Re-auth**:
```
Before Sensitive Action:
┌─────────────────────────────────────┐
│                                     │
│    Confirm Your Identity            │
│                                     │
│    You're about to:                 │
│    • Change your password           │
│                                     │
│    Please verify with Face ID       │
│    to continue.                     │
│                                     │
│    ┌─────────────────────────────┐  │
│    │     Verify with Face ID     │  │
│    └─────────────────────────────┘  │
│                                     │
│           Cancel                    │
│                                     │
└─────────────────────────────────────┘

Actions Requiring Re-auth:
├── Password change
├── Email change
├── Payment methods
├── Viewing saved passwords
├── Deleting account
└── High-value transactions
```

**Session Timeout**:
```typescript
const sessionConfig = {
  // Auto-lock timing
  backgroundTimeout: 5 * 60,     // 5 minutes
  inactivityTimeout: 15 * 60,    // 15 minutes

  // Re-auth requirements
  requireReauth: {
    afterBackground: true,
    afterInactivity: true,
    forSensitiveActions: true,
  },

  // Grace period
  gracePeriod: 30,  // Seconds after unlock
};
```

### 7. Passkey Integration

**Passkey Sign-In**:
```
Passkey Authentication:
┌─────────────────────────────────────┐
│                                     │
│    Sign in to Leviosa               │
│                                     │
│    ┌─────────────────────────────┐  │
│    │ 🔑 Sign in with Passkey    │  │
│    └─────────────────────────────┘  │
│                                     │
│    ─── or ───                       │
│                                     │
│    Email                            │
│    ┌─────────────────────────────┐  │
│    │                             │  │
│    └─────────────────────────────┘  │
│                                     │
│    Password                         │
│    ┌─────────────────────────────┐  │
│    │                             │  │
│    └─────────────────────────────┘  │
│                                     │
│    [Sign In]                        │
│                                     │
└─────────────────────────────────────┘
```

**Passkey Creation**:
```
Create Passkey:
┌─────────────────────────────────────┐
│                                     │
│    Create a Passkey                 │
│                                     │
│    Passkeys are a secure            │
│    replacement for passwords.       │
│                                     │
│    ✓ Faster sign-in                 │
│    ✓ Protected by Face ID          │
│    ✓ Synced to your devices        │
│    ✓ Phishing-resistant            │
│                                     │
│    ┌─────────────────────────────┐  │
│    │    Create Passkey           │  │
│    └─────────────────────────────┘  │
│                                     │
│        Keep using password          │
│                                     │
└─────────────────────────────────────┘
```

### 8. Platform-Specific Implementation

**iOS Implementation**:
```swift
// LocalAuthentication framework
import LocalAuthentication

let context = LAContext()

// Check availability
var error: NSError?
if context.canEvaluatePolicy(.deviceOwnerAuthenticationWithBiometrics, error: &error) {
    // Biometrics available
    let biometryType = context.biometryType // .faceID, .touchID, .opticID
}

// Authenticate
context.evaluatePolicy(
    .deviceOwnerAuthenticationWithBiometrics,
    localizedReason: "Sign in to Leviosa"
) { success, error in
    if success {
        // Authenticated
    } else {
        // Handle error
    }
}

// Policies
.deviceOwnerAuthenticationWithBiometrics  // Biometrics only
.deviceOwnerAuthentication                 // Biometrics + passcode fallback
```

**Android Implementation**:
```kotlin
// BiometricPrompt
val executor = ContextCompat.getMainExecutor(this)
val biometricPrompt = BiometricPrompt(
    this,
    executor,
    object : BiometricPrompt.AuthenticationCallback() {
        override fun onAuthenticationSucceeded(result: AuthenticationResult) {
            // Authenticated
        }
        override fun onAuthenticationFailed() {
            // Single attempt failed
        }
        override fun onAuthenticationError(errorCode: Int, errString: CharSequence) {
            // Authentication error
        }
    }
)

val promptInfo = BiometricPrompt.PromptInfo.Builder()
    .setTitle("Sign in to Leviosa")
    .setSubtitle("user@email.com")
    .setAllowedAuthenticators(
        BiometricManager.Authenticators.BIOMETRIC_STRONG or
        BiometricManager.Authenticators.DEVICE_CREDENTIAL
    )
    .build()

biometricPrompt.authenticate(promptInfo)

// Authenticator types
BIOMETRIC_STRONG    // Class 3 biometrics only
BIOMETRIC_WEAK      // Class 2 or 3 biometrics
DEVICE_CREDENTIAL   // PIN/pattern/password
```

### 9. Error Handling

**Error States**:
```
Not Enrolled:
┌─────────────────────────────────────┐
│                                     │
│    Set Up Face ID                   │
│                                     │
│    Face ID is not set up on your    │
│    device.                          │
│                                     │
│    ┌─────────────────────────────┐  │
│    │    Open Settings            │  │
│    └─────────────────────────────┘  │
│                                     │
│        Use Password Instead         │
│                                     │
└─────────────────────────────────────┘

Hardware Not Available:
┌─────────────────────────────────────┐
│                                     │
│    Biometrics Unavailable           │
│                                     │
│    This device doesn't support      │
│    biometric authentication.        │
│                                     │
│    You can sign in with your        │
│    password instead.                │
│                                     │
│    ┌─────────────────────────────┐  │
│    │    Sign In with Password    │  │
│    └─────────────────────────────┘  │
│                                     │
└─────────────────────────────────────┘
```

### 10. Accessibility

**Biometric Accessibility**:
```
WCAG 2.2 Requirement:
├── Biometrics cannot be ONLY method
├── Must have cognitive function alternative
├── Device credential counts as alternative
├── Password/PIN always available

Screen Reader:
├── Announce authentication prompt
├── Describe biometric type available
├── Clear error messages
├── Announce success/failure

Motor Accessibility:
├── Touch ID works with various finger positions
├── Face ID works at angles
├── Large fallback buttons
└── No time pressure
```

## Deliverables

For: $ARGUMENTS

Provide:
1. **Auth Flow Design**: Setup, sign-in, re-auth flows
2. **Prompt Design**: System prompts, custom UI
3. **State Handling**: All states and transitions
4. **Fallback Strategy**: Alternative auth methods
5. **Security Patterns**: Sensitive action confirmation
6. **Passkey Integration**: Creation and sign-in
7. **Error Messages**: All error scenarios
8. **Platform Specifics**: iOS and Android implementations
9. **Accessibility**: Alternative methods, screen reader
10. **Settings UI**: Biometric management screen
