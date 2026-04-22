export const metadata = {
  title: 'CVE-2025-55182 Test App',
  description: 'Vulnerable Next.js app for testing React2Shell',
}

export default function RootLayout({ children }) {
  return (
    <html lang="en">
      <body>{children}</body>
    </html>
  )
}
