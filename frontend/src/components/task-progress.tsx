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
  // «100 %» mientras quede una sola tarea abierta.
  const percent = total > 0 ? Math.floor((done / total) * 100) : 0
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
      <Progress
        className="*:data-[slot=progress-indicator]:bg-blue-600"
        value={percent}
        aria-label="Progreso de las tareas"
        aria-valuetext={`${summary} (${percent} %)`}
      />
    </div>
  )
}
