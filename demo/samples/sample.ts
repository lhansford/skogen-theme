import { readFileSync } from "node:fs";

// TODO: CLANKER-COMMENT: Sample comment that shows the comment colour.
export enum Mode {
  Dark = "dark",
  Light = "light",
}

interface ThemeOptions {
  name: string;
  mode: Mode;
  retries?: number;
}

const MAX_RETRIES = 3;

export async function loadTheme(path: string, options: ThemeOptions): Promise<Record<string, string>> {
  if (options.retries && options.retries > MAX_RETRIES) {
    throw new Error(`Too many retries for ${options.name}`);
  }
  const colors = JSON.parse(readFileSync(path, "utf8")) as Record<string, string>;
  return { ...colors, name: options.name, valid: String(/^#[0-9a-f]{6}$/i.test(colors.bg)) };
}

class Palette {
  static readonly size = 16;
  constructor(private colors: string[] = []) {}

  get first(): string | null {
    return this.colors[0] ?? null;
  }
}
