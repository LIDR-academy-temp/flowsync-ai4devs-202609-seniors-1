// PostToolUse hook (Write|Edit): formatea con Prettier el archivo editado
// solo si está dentro de frontend/src. Lee el JSON del hook por stdin (sin jq)
// y usa la API de Prettier instalada en frontend/, sin lanzar procesos
// (evita los problemas de .cmd/espacios en rutas en Windows).
import { readFile, writeFile } from 'node:fs/promises'
import { createRequire } from 'node:module'
import path from 'node:path'
import { fileURLToPath } from 'node:url'

const projectDir = process.env.CLAUDE_PROJECT_DIR
  ? path.resolve(process.env.CLAUDE_PROJECT_DIR)
  : path.resolve(path.dirname(fileURLToPath(import.meta.url)), '..', '..')
const frontendDir = path.join(projectDir, 'frontend')
const srcDir = path.join(frontendDir, 'src')

let raw = ''
for await (const chunk of process.stdin) raw += chunk

let filePath
try {
  filePath = JSON.parse(raw)?.tool_input?.file_path
} catch {
  process.exit(0) // entrada inesperada: no bloquear
}
if (typeof filePath !== 'string' || filePath === '') process.exit(0)

const target = path.resolve(projectDir, filePath)
const rel = path.relative(srcDir, target)
// Fuera de frontend/src (o es la propia carpeta): no hacer nada.
// En Windows path.relative ya compara sin distinguir mayúsculas.
const inside = rel !== '' && !rel.startsWith('..') && !path.isAbsolute(rel)
if (!inside) process.exit(0)

try {
  const require = createRequire(path.join(frontendDir, 'package.json'))
  const prettier = require('prettier') // build CJS de Prettier 3 (API async completa)

  const info = await prettier.getFileInfo(target, {
    ignorePath: path.join(frontendDir, '.prettierignore'),
  })
  if (info.ignored || !info.inferredParser) process.exit(0) // tipo no soportado o ignorado

  const source = await readFile(target, 'utf8')
  const config = (await prettier.resolveConfig(target)) ?? {}
  const formatted = await prettier.format(source, { ...config, filepath: target })
  if (formatted !== source) await writeFile(target, formatted, 'utf8')
} catch (error) {
  // Error no bloqueante: Claude lo ve en stderr, pero la edición se mantiene.
  console.error(`[format-frontend] ${filePath}: ${error?.message ?? error}`)
  process.exit(1)
}
