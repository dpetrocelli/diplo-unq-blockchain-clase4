import { Providers } from './providers';

export const metadata = {
  title: 'Token DApp',
  description: 'Interact with MyToken ERC-20',
};

export default function RootLayout({
  children,
}: {
  children: React.ReactNode;
}) {
  return (
    <html lang="en">
      <body>
        <Providers>{children}</Providers>
      </body>
    </html>
  );
}
