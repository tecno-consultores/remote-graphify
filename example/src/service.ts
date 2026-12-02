export function normalizeTag(raw: string): string {
  return raw.trim().toLowerCase();
}

export function formatServiceLabel(name: string, tag: string): string {
  return `${name}:${normalizeTag(tag)}`;
}
