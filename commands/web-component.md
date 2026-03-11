# /web-component - Component Generation

Generate UI components for React, Vue, Angular, and Svelte with best practices.

## Framework-Specific Templates

### React Component

```
/web-component Create a Button component with variants and loading state
```

Generates:

```tsx
// components/Button/Button.tsx
import { forwardRef, ButtonHTMLAttributes } from "react";
import { cn } from "@/lib/utils";
import { Loader2 } from "lucide-react";

interface ButtonProps extends ButtonHTMLAttributes<HTMLButtonElement> {
  variant?: "primary" | "secondary" | "outline" | "ghost";
  size?: "sm" | "md" | "lg";
  isLoading?: boolean;
}

export const Button = forwardRef<HTMLButtonElement, ButtonProps>(
  (
    {
      className,
      variant = "primary",
      size = "md",
      isLoading,
      children,
      disabled,
      ...props
    },
    ref,
  ) => {
    return (
      <button
        ref={ref}
        className={cn(
          "inline-flex items-center justify-center rounded-md font-medium transition-colors",
          "focus-visible:outline-none focus-visible:ring-2 focus-visible:ring-offset-2",
          "disabled:pointer-events-none disabled:opacity-50",
          {
            "bg-primary text-primary-foreground hover:bg-primary/90":
              variant === "primary",
            "bg-secondary text-secondary-foreground hover:bg-secondary/80":
              variant === "secondary",
            "border border-input hover:bg-accent hover:text-accent-foreground":
              variant === "outline",
            "hover:bg-accent hover:text-accent-foreground": variant === "ghost",
          },
          {
            "h-8 px-3 text-sm": size === "sm",
            "h-10 px-4 py-2": size === "md",
            "h-12 px-6 text-lg": size === "lg",
          },
          className,
        )}
        disabled={disabled || isLoading}
        {...props}
      >
        {isLoading && <Loader2 className="mr-2 h-4 w-4 animate-spin" />}
        {children}
      </button>
    );
  },
);

Button.displayName = "Button";
```

### Vue 3 Component

```
/web-component Create a Modal component with Vue 3 Composition API
```

Generates:

```vue
<!-- components/Modal.vue -->
<script setup lang="ts">
import { ref, watch } from "vue";

interface Props {
  modelValue: boolean;
  title?: string;
  size?: "sm" | "md" | "lg";
}

const props = withDefaults(defineProps<Props>(), {
  title: "",
  size: "md",
});

const emit = defineEmits<{
  (e: "update:modelValue", value: boolean): void;
  (e: "close"): void;
}>();

const close = () => {
  emit("update:modelValue", false);
  emit("close");
};

// Close on escape key
const handleKeydown = (e: KeyboardEvent) => {
  if (e.key === "Escape") close();
};
</script>

<template>
  <Teleport to="body">
    <Transition name="modal">
      <div
        v-if="modelValue"
        class="modal-overlay"
        @click.self="close"
        @keydown="handleKeydown"
      >
        <div :class="['modal-content', `modal-${size}`]">
          <header v-if="title" class="modal-header">
            <h2>{{ title }}</h2>
            <button @click="close" aria-label="Close">×</button>
          </header>
          <main class="modal-body">
            <slot />
          </main>
          <footer class="modal-footer">
            <slot name="footer" />
          </footer>
        </div>
      </div>
    </Transition>
  </Teleport>
</template>
```

### Angular Component

```
/web-component Create an Angular data table component with sorting
```

Generates standalone component with signals and modern patterns.

### Svelte Component

```
/web-component Create a Svelte toast notification component
```

Generates:

```svelte
<!-- components/Toast.svelte -->
<script lang="ts">
  import { fade, fly } from 'svelte/transition';
  import { createEventDispatcher } from 'svelte';

  export let message: string;
  export let type: 'success' | 'error' | 'warning' | 'info' = 'info';
  export let duration: number = 5000;

  const dispatch = createEventDispatcher();

  $: if (duration > 0) {
    setTimeout(() => dispatch('close'), duration);
  }
</script>

<div
  class="toast toast-{type}"
  in:fly={{ y: 50, duration: 300 }}
  out:fade={{ duration: 200 }}
>
  <span class="toast-message">{message}</span>
  <button class="toast-close" on:click={() => dispatch('close')}>×</button>
</div>
```

## Component Types

### Data Display

```
/web-component Create a data table with pagination and sorting
/web-component Create a card component with image and actions
/web-component Create a stats card with trend indicator
```

### Forms

```
/web-component Create a form input with validation and error messages
/web-component Create a select dropdown with search
/web-component Create a file upload with drag and drop
```

### Navigation

```
/web-component Create a sidebar navigation with collapsible sections
/web-component Create a breadcrumb component
/web-component Create a tabs component with keyboard navigation
```

### Feedback

```
/web-component Create a loading skeleton component
/web-component Create an alert component with dismiss
/web-component Create a progress bar with animation
```

## Options

### With Storybook

```
/web-component Create Button component with Storybook stories
```

### With Tests

```
/web-component Create Modal component with unit tests
```

### Accessible

```
/web-component Create dropdown menu with ARIA attributes and keyboard nav
```

## ChipOS App Pack

- **Tier:** Free
- **App ID:** web-development
- **Extension:** chipos-web-development
