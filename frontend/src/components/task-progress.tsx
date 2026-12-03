type TaskProgressProps = {
  /** Tareas del equipo en estado «Hecho». */
  done: number
  /** Todas las tareas del equipo, sea cual sea su estado. */
  total: number
}

/**
 * Qué parte del trabajo del equipo está hecha. Se calcula sobre todas las
 * tareas y no sobre la lista visible: la lista nunca mezcla hechas con
 * abiertas, así que sobre ella la barra marcaría siempre 0 % o 100 %.
 */
export function TaskProgress({ done, total }: TaskProgressProps) {
  const percent = total > 0 ? Math.round((done / total) * 100) : 0

  return (
    <div className="bg-background mb-4 rounded-lg border p-4">
      <div className="mb-2 flex items-baseline justify-between gap-4 text-sm">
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
