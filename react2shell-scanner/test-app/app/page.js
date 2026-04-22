import { submitAction } from './actions';

export default function Home() {
  return (
    <main style={{ padding: '2rem' }}>
      <h1>CVE-2025-55182 Test Application</h1>
      <p>This is a vulnerable Next.js application for testing React2Shell detection.</p>
      <p>React version: 19.1.0 (VULNERABLE)</p>
      <p>Next.js version: 15.3.2 (VULNERABLE)</p>
      <p>Server Actions: ENABLED</p>

      <form action={submitAction}>
        <input type="text" name="test" defaultValue="test data" />
        <button type="submit">Test Server Action</button>
      </form>
    </main>
  );
}
