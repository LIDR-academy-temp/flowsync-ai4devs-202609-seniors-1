import { Progress } from '@/components/ui/progress'

type TaskProgressProps = {
  done: number
  total: number
}

/**
 * Cuánto del trabajo de la vista está terminado. La cifra va escrita además de
 * pintada: una barra sola no dice si son 3 de 4 o 300 de 400, y es la misma
 * proporción con un significado muy distinto para el equipo.
 */
export function TaskProgress({ done, total }: TaskProgressProps) {
  // Se redondea hacia abajo a propósito: un 99,6 % no puede leerse como
  // «100 %» mientras quede una sola tarea abierta. Se multiplica antes de
  // dividir: `29 / 100 * 100` da 28,999… en coma flotante y el suelo, 28.
  const percent = total > 0 ? Math.floor((done * 100) / total) : 0
  const summary = `${done} de ${total} ${total === 1 ? 'tarea hecha' : 'tareas hechas'}`

  return (
    <div className="grid gap-2">
      <div className="flex items-baseline justify-between gap-4 text-sm">
        <span className="text-muted-foreground">{summary}</span>
        <span className="font-medium tabular-nums">{percent} %</span>
      </div>
      {/* Azul a pelo, como excepción pedida a la regla de tokens de
          CLAUDE.md. Se pinta desde aquí, sobre el indicador, para no tocar
          el diseño de `ui/progress.tsx`, que es del catálogo. */}
      {/* `ui/progress.tsx` usa `value` para pintar el indicador pero no se lo
          pasa a Radix, que sin él deja la barra indeterminada y sin
          `aria-valuenow`. Radix aplica las props recibidas después de las
          suyas, así que declararlo aquí le gana sin tocar el catálogo. */}
      <Progress
        className="*:data-[slot=progress-indicator]:bg-blue-600"
        value={percent}
        aria-valuenow={percent}
        aria-label="Progreso de las tareas"
        aria-valuetext={`${summary} (${percent} %)`}
      />
    </div>
  )
}
