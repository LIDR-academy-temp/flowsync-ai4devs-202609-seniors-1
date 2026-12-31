type TaskProgressProps = {
  done: number
  total: number
}

/** Cuánto del trabajo del equipo está hecho, sea cual sea el filtro puesto. */
export function TaskProgress({ done, total }: TaskProgressProps) {
  const percentage = Math.round((done / total) * 100)
  const label = `${done} de ${total} ${total === 1 ? 'tarea hecha' : 'tareas hechas'}`

  return (
    <div className="grid gap-1.5">
      <div className="flex justify-between gap-4 text-sm">
        <span>{label}</span>
        <span className="text-muted-foreground">{percentage} %</span>
      </div>
      <div
        className="bg-border h-2 overflow-hidden rounded-full"
        role="progressbar"
        aria-label="Progreso del equipo"
        aria-valuemin={0}
        aria-valuemax={total}
        aria-valuenow={done}
        aria-valuetext={label}
      >
        <div
          className="h-full bg-[#2563eb] transition-[width]"
          style={{ width: `${percentage}%` }}
        />
      </div>
    </div>
  )
}
