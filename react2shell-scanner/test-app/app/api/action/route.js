export async function POST(request) {
  'use server';

  // This endpoint is vulnerable to CVE-2025-55182
  // It accepts Server Action payloads without proper validation

  return new Response(JSON.stringify({ success: true }), {
    headers: { 'Content-Type': 'application/json' },
  });
}
