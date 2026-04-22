'use server';

// This is a vulnerable Server Action that processes Flight protocol payloads
// CVE-2025-55182 - Default Next.js Server Actions are vulnerable

export async function submitAction(formData) {
  // Standard Server Action - vulnerable by default in Next.js 15.3.2
  // The vulnerability is in how React Server Components deserialize
  // the Flight protocol payload, not in this code itself

  return {
    success: true,
    message: 'Action processed'
  };
}
