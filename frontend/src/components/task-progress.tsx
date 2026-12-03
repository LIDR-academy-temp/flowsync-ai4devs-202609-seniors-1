type TaskProgressProps = {
  completed: number
  total: number
}

export function TaskProgress({ completed, total }: TaskProgressProps) {
  const percentage = total > 0 ? Math.round((completed / total) * 100) : 0

  return (
    <section className="bg-background mb-4 rounded-lg border p-4">
      <div className="mb-2 flex items-center justify-between gap-4 text-sm">
        <span className="font-medium">Progreso</span>
        <span className="text-muted-foreground">
          {completed} de {total} completadas ({percentage}%)
        </span>
      </div>
      <div
        role="progressbar"
        aria-label="Tareas completadas"
        aria-valuemin={0}
        aria-valuemax={100}
        aria-valuenow={percentage}
        aria-valuetext={`${completed} de ${total} tareas completadas`}
        className="bg-muted h-2 overflow-hidden rounded-full"
      >
        <div
          className="bg-blue-600 h-full transition-all"
          style={{ width: `${percentage}%` }}
        />
      </div>
    </section>
  )
}
