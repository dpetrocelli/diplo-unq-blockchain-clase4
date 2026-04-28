# Clase 4 — Frontend de credenciales + Seguridad

Diplomatura Blockchain UNQ — Módulo 4.

## ¿Qué es esto?

Dos cosas en un mismo repo:

1. **`frontend/`** — Una DApp Next.js que se conecta al contrato `AcademicCredentials` deployado en clase 3 y permite:
   - Ver tus credenciales (modo estudiante)
   - Emitir credenciales (modo issuer / decano)
2. **`security-lab/`** — Laboratorio de reentrancy: vault vulnerable + dos versiones seguras (CEI y `ReentrancyGuard`) + test que demuestra el ataque y la defensa

## Pre-requisitos

- Tener completa la clase 3 — necesitan el address del `AcademicCredentials` deployado en Sepolia
- Foundry instalado
- Node.js 18+ (recomendado 20+) — si no tenés: `curl -o- https://raw.githubusercontent.com/nvm-sh/nvm/v0.40.1/install.sh | bash && nvm install 20`

## Setup del frontend

```bash
git clone https://github.com/dpetrocelli/diplo-unq-blockchain-clase4.git
cd diplo-unq-blockchain-clase4/frontend
npm install
```

### 1. Conseguir un WalletConnect Project ID (gratis)

1. Ir a <https://cloud.walletconnect.com/> (o <https://cloud.reown.com/>)
2. Crear cuenta + nuevo proyecto
3. Copiar el `Project ID`
4. Pegarlo en `wagmi.ts` reemplazando `YOUR_WALLETCONNECT_PROJECT_ID`

### 2. Pegar la dirección de tu contrato

Editar `contracts/credentials.ts` y reemplazar `CREDENTIALS_ADDRESS` con la address que obtuvieron al deployar `AcademicCredentials` en clase 3.

### 3. Correr en modo dev

```bash
npm run dev
```

Abrir <http://localhost:3000>. Conectar MetaMask en **Sepolia**.

- Si la wallet conectada es la que deployó el contrato → ven el formulario "Emitir credencial"
- Si es otra wallet → solo ven la lectura de "mis credenciales"

## Setup del security-lab

```bash
cd security-lab
forge install foundry-rs/forge-std --shallow
forge install OpenZeppelin/openzeppelin-contracts --shallow
forge build
forge test -vvv
```

Tienen que ver `8 passed; 0 failed`.

El test `test_ReentrancyAttack` muestra cómo un atacante drena el `VulnerableVault`. Los tests `test_SecureVaultCEI_PreventsReentrancy` y `test_SecureVaultGuard_PreventsReentrancy` muestran las dos formas de defenderse:

| Defensa | Cómo |
|---|---|
| **CEI (Checks-Effects-Interactions)** | Actualizar estado **antes** de llamar a `.call{}`. Mismo patrón que pone OpenZeppelin |
| **`ReentrancyGuard`** | Modificador `nonReentrant` de OpenZeppelin que pone un mutex |

## Análisis estático con Slither (bonus)

```bash
pip install slither-analyzer
cd security-lab
slither .
```

Slither va a marcar el `VulnerableVault.withdraw()` como **High severity reentrancy**. Eso es exactamente lo que esperamos — es el contrato roto a propósito.

## Estructura

```
.
├── frontend/
│   ├── app/
│   │   ├── components/
│   │   │   ├── MyCredential.tsx      # lectura: balance + tokenURI + isValid
│   │   │   └── IssueCredential.tsx   # escritura: solo el issuer
│   │   ├── layout.tsx
│   │   ├── page.tsx                  # arma la UI
│   │   └── providers.tsx             # wagmi + RainbowKit + react-query
│   ├── contracts/
│   │   └── credentials.ts            # ABI + address (poner la suya)
│   ├── wagmi.ts                      # config Sepolia
│   └── package.json
└── security-lab/
    ├── foundry.toml
    ├── src/
    │   ├── VulnerableVault.sol       # contrato vulnerable + Attacker
    │   └── SecureVault.sol           # CEI + ReentrancyGuard
    └── test/
        └── Reentrancy.t.sol          # 8 tests
```

## Tarea para el TP final

El TP final es un **sistema de certificación de títulos UNQ** completo. Tienen que extender lo de clase 3 y 4 con:

- `AccessControl` con `ISSUER_ROLE` (decanos) y `VERIFIER_ROLE` (cualquiera consulta)
- **Soulbound**: que los títulos no se puedan transferir (override `_update`)
- Frontend con dos rutas: `/admin` (panel de issuer) y `/verify/:tokenId` (verificación pública)
- Metadata real en IPFS con foto del estudiante + hash del PDF del título
- `SECURITY.md` con análisis Slither y checklist completo

El spec completo se va a publicar en el campus.
