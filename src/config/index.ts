import path from "path";
import { z } from "zod";

const configSchema = z.object({
  PORT: z.coerce.number().int().positive().default(3000),
  PLAYWRIGHT_HEADLESS: z
    .string()
    .optional()
    .transform((value) => value !== "false"),
  ALLOW_FILE_URLS: z
    .string()
    .optional()
    .transform((value) => value === "true"),
  ALLOWED_HOSTS: z.string().optional(),
  SESSION_TTL_MS: z.coerce.number().int().positive().default(15 * 60 * 1000),
  SCREENSHOT_TTL_MS: z.coerce.number().int().positive().default(15 * 60 * 1000),
  SCREENSHOT_DIR: z.string().optional().default("screenshots"),
  PUBLIC_BASE_URL: z.string().optional()
});

const parsed = configSchema.parse(process.env);

const allowedHosts = parsed.ALLOWED_HOSTS
  ? parsed.ALLOWED_HOSTS.split(",").map((host) => host.trim()).filter(Boolean)
  : [];

export const config = {
  port: parsed.PORT,
  headless: parsed.PLAYWRIGHT_HEADLESS,
  allowFileUrls: parsed.ALLOW_FILE_URLS,
  allowedHosts,
  sessionTtlMs: parsed.SESSION_TTL_MS,
  screenshotTtlMs: parsed.SCREENSHOT_TTL_MS,
  screenshotDir: path.resolve(process.cwd(), parsed.SCREENSHOT_DIR),
  publicBaseUrl: parsed.PUBLIC_BASE_URL ?? `http://localhost:${parsed.PORT}`
};
