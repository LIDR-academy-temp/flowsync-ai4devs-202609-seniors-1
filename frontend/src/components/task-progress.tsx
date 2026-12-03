import type { Task } from '@/lib/types'

type TaskProgressProps = {
  /** Las tareas de la vista actual sobre las que se mide el avance. */
  tasks: readonly Task[]
}

/**
 * Qué parte de las tareas de la vista está en «Hecho». Con la lista vacía no
 * se pinta nada: un 0 % sobre cero tareas no dice nada útil.
 */
export function TaskProgress({ tasks }: TaskProgressProps) {
  const total = tasks.length
  if (total === 0) return null

  const done = tasks.filter((task) => task.status === 'done').length
  const percent = Math.round((done / total) * 100)
  const summary = `${done} de ${total} ${total === 1 ? 'tarea hecha' : 'tareas hechas'}`

  return (
    <div className="mb-4 grid gap-1.5">
      <div className="flex items-baseline justify-between text-sm">
        <span id="task-progress-label" className="font-medium">
          Progreso
        </span>
        <span className="text-muted-foreground tabular-nums">
          {summary} · {percent} %
        </span>
      </div>
      <div
        className="bg-secondary h-2 w-full overflow-hidden rounded-full"
        role="progressbar"
        aria-labelledby="task-progress-label"
        aria-valuemin={0}
        aria-valuemax={total}
        aria-valuenow={done}
        aria-valuetext={`${summary} (${percent} %)`}
      >
        <div
          className="bg-progress h-full rounded-full transition-[width] duration-300"
          style={{ width: `${percent}%` }}
        />
      </div>
    </div>
  )
}
