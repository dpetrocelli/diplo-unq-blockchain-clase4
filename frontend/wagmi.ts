import { getDefaultConfig } from '@rainbow-me/rainbowkit';
import { sepolia } from 'wagmi/chains';

// Get your Project ID free at https://cloud.walletconnect.com (Reown Cloud)
const projectId = 'YOUR_WALLETCONNECT_PROJECT_ID';

export const config = getDefaultConfig({
  appName: 'MyToken DApp',
  projectId,
  chains: [sepolia],
  ssr: true, // Required for Next.js App Router
});
