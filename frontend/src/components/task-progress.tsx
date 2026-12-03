type TaskProgressProps = {
  done: number
  total: number
}

/**
 * Cuánto del trabajo del equipo está ya hecho: hechas sobre el total, sea cual
 * sea el estado del resto. No mide lo que hay en pantalla: la vista por defecto
 * deja fuera las hechas a propósito, y medirla daría siempre 0 %.
 *
 * El porcentaje se redondea hacia abajo: un 99,5 % no puede anunciarse como
 * «100 %» mientras quede algo abierto.
 */
export function TaskProgress({ done, total }: TaskProgressProps) {
  const percent = total > 0 ? Math.floor((done / total) * 100) : 0
  const label =
    total === 1 ? `${done} de 1 tarea hecha` : `${done} de ${total} tareas hechas`

  return (
    <div className="bg-background mb-6 rounded-lg border p-4">
      <div className="mb-2 flex items-baseline justify-between gap-4 text-sm">
        <span id="task-progress-label" className="font-medium">
          Avance del equipo
        </span>
        <span className="text-muted-foreground tabular-nums">
          {label} · {percent} %
        </span>
      </div>
      <div
        className="bg-muted h-2 overflow-hidden rounded-full"
        role="progressbar"
        aria-labelledby="task-progress-label"
        aria-valuemin={0}
        aria-valuemax={total}
        aria-valuenow={done}
        aria-valuetext={`${label}, ${percent} %`}
      >
        <div
          className="bg-progress h-full rounded-full transition-[width]"
          style={{ width: `${percent}%` }}
        />
      </div>
    </div>
  )
}
