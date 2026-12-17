import { spawnSync } from "node:child_process";
import readline from "node:readline/promises";
import { stdin as input, stdout as output } from "node:process";

function normalizeConnectionUrl({ host, port, user, password, database }) {
  const cleanHost = host.trim().replace(/^<|>$/g, "");
  const cleanPort = (port || "4000").trim();
  const cleanUser = user.trim().replace(/^<|>$/g, "");
  const cleanDb = (database || "kampus_bite").trim().replace(/^<|>$/g, "");

  if (!cleanHost || cleanHost === "HOST" || /[<>]/.test(cleanHost)) {
    throw new Error("Host TiDB Cloud tidak valid. Isi dengan hostname asli, misal: gateway01.ap-southeast-1.prod.aws.tidbcloud.com");
  }
  if (!cleanUser || cleanUser === "USER") {
    throw new Error("Username TiDB Cloud belum diisi dengan benar.");
  }

  const encodedUser = encodeURIComponent(cleanUser);
  const encodedPass = encodeURIComponent(password);
  return `mysql://${encodedUser}:${encodedPass}@${cleanHost}:${cleanPort}/${encodeURIComponent(cleanDb)}?sslaccept=strict`;
}

function parseRawUrl(rawUrl) {
  const trimmed = rawUrl.trim();
  if (/[<>]/.test(trimmed)) {
    throw new Error(
      "URL masih berisi placeholder <...>. Ganti <USER>, <PASSWORD>, dan <HOST> dengan nilai asli dari TiDB Cloud.",
    );
  }
  const parsed = new URL(trimmed);
  if (parsed.protocol !== "mysql:") {
    throw new Error("URL database harus diawali mysql://");
  }
  if (!parsed.searchParams.has("sslaccept")) {
    parsed.searchParams.set("sslaccept", "strict");
  }
  return parsed.toString();
}

function runStep(command, args, env) {
  const result = spawnSync(command, args, {
    stdio: "inherit",
    shell: process.platform === "win32",
    env,
  });
  if (result.status !== 0) {
    process.exit(result.status ?? 1);
  }
}

async function main() {
  const rl = readline.createInterface({ input, output });
  try {
    console.log("=== Setup Schema & Seed TiDB Cloud untuk KampusBite ===");
    console.log("Ambil detail koneksi dari TiDB Cloud: Cluster -> Connect -> pilih 'Prisma' atau 'General'.\n");

    const mode = (
      await rl.question("Sudah punya full DATABASE_URL dari TiDB Cloud? (y/n) [n]: ")
    )
      .trim()
      .toLowerCase();

    let databaseUrl;
    if (mode === "y" || mode === "yes") {
      const rawUrl = await rl.question("Paste DATABASE_URL TiDB Cloud: ");
      databaseUrl = parseRawUrl(rawUrl);
    } else {
      const host = await rl.question("Host (cth: gateway01.ap-southeast-1.prod.aws.tidbcloud.com): ");
      const port = (await rl.question("Port [4000]: ")) || "4000";
      const user = await rl.question("Username (cth: 2AbCdEfG.root): ");
      const password = await rl.question("Password: ");
      const database = (await rl.question("Nama Database [kampus_bite]: ")) || "kampus_bite";
      databaseUrl = normalizeConnectionUrl({ host, port, user, password, database });
    }

    const childEnv = { ...process.env, DATABASE_URL: databaseUrl };

    console.log("\n1) Menjalankan Prisma db push ke TiDB Cloud...");
    runStep("npx", ["prisma", "db", "push", "--schema=apps/api/prisma/schema.prisma"], childEnv);

    console.log("\n2) Menjalankan seeding data awal ke TiDB Cloud...");
    runStep("npm", ["run", "prisma:seed"], childEnv);

    console.log("\nSelesai! Database TiDB Cloud siap digunakan untuk KampusBite & Vercel.");
  } finally {
    rl.close();
  }
}

main().catch((err) => {
  console.error("\nGagal:", err instanceof Error ? err.message : err);
  process.exit(1);
});
