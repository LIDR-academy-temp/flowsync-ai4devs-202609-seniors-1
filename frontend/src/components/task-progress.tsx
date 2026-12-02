type TaskProgressProps = {
  /** Tareas del equipo en estado «Hecho». */
  done: number
  /** Todas las tareas del equipo, en cualquier estado. */
  total: number
}

/**
 * Cuánto del trabajo del equipo está ya hecho.
 *
 * Mide sobre todas las tareas y no sobre las que enseña la lista, a propósito:
 * la lista se acota por estado, así que dentro de ella la parte hecha sería
 * siempre 0 % o 100 %. Por eso la barra es la misma con cualquier filtro.
 *
 * Con cero tareas no se pinta: un 0 % ahí diría «no habéis hecho nada» cuando
 * lo cierto es que todavía no hay nada que hacer, y de eso ya se ocupa el
 * estado vacío de la lista.
 */
export function TaskProgress({ done, total }: TaskProgressProps) {
  if (total === 0) return null

  // Redondeado hacia abajo: un 99,6 % no puede leerse «100 %» mientras quede
  // algo abierto.
  const percent = Math.floor((done / total) * 100)
  const summary =
    total === 1
      ? `${done} de 1 tarea hecha`
      : `${done} de ${total} tareas hechas`

  return (
    <div className="mb-6 grid gap-2">
      <div className="flex items-baseline justify-between gap-4 text-sm">
        <span id="task-progress-label" className="font-medium">
          Progreso del equipo
        </span>
        <span className="text-muted-foreground tabular-nums">
          {summary} · {percent} %
        </span>
      </div>
      <div
        role="progressbar"
        aria-labelledby="task-progress-label"
        aria-valuemin={0}
        aria-valuemax={total}
        aria-valuenow={done}
        aria-valuetext={`${summary}, el ${percent} %`}
        className="bg-progress/20 h-2 overflow-hidden rounded-full"
      >
        <div
          className="bg-progress h-full transition-[width] duration-300"
          style={{ width: `${(done / total) * 100}%` }}
        />
      </div>
    </div>
  )
}
