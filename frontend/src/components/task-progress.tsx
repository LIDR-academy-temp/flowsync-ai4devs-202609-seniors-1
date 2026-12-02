type TaskProgressProps = {
  done: number
  total: number
}

/**
 * Qué parte del trabajo del equipo está hecha. Cuenta todas las tareas del
 * equipo y no solo las de la vista: la lista nunca enseña a la vez hechas y no
 * hechas, así que medir lo visible daría siempre 0 % o 100 %.
 */
export function TaskProgress({ done, total }: TaskProgressProps) {
  const percent = total === 0 ? 0 : Math.round((done / total) * 100)

  return (
    <div className="mb-6 grid gap-2">
      <div className="flex items-baseline justify-between gap-4 text-sm">
        <span id="task-progress-label" className="font-medium">
          Progreso del equipo
        </span>
        <span className="text-muted-foreground tabular-nums">
          {total === 0
            ? 'Sin tareas todavía'
            : `${done} de ${total} hechas · ${percent} %`}
        </span>
      </div>
      <div
        className="bg-muted h-2 overflow-hidden rounded-full"
        role="progressbar"
        aria-labelledby="task-progress-label"
        aria-valuemin={0}
        aria-valuemax={100}
        aria-valuenow={percent}
        aria-valuetext={`${done} de ${total} tareas hechas`}
      >
        <div
          className="bg-progress h-full rounded-full transition-[width] duration-300"
          style={{ width: `${percent}%` }}
        />
      </div>
    </div>
  )
}
