import { Progress } from '@/components/ui/progress'
import type { Task } from '@/lib/types'

type TaskProgressProps = {
  /** Las tareas que se están viendo ahora mismo, ya filtradas. */
  tasks: readonly Task[]
}

/**
 * Qué parte de lo que hay en pantalla está hecho. Cuenta sobre la lista que se
 * ve, no sobre el total del equipo: si el filtro deja fuera las hechas, la
 * barra lo refleja en vez de inventarse un número que no está a la vista.
 */
export function TaskProgress({ tasks }: TaskProgressProps) {
  const total = tasks.length
  const done = tasks.filter((task) => task.status === 'done').length
  const percent = total === 0 ? 0 : Math.round((done / total) * 100)

  return (
    <div className="grid gap-2">
      <div className="flex items-baseline justify-between gap-4 text-sm">
        <span id="task-progress-label" className="font-medium">
          Progreso
        </span>
        <span className="text-muted-foreground tabular-nums">
          {done} de {total} {total === 1 ? 'hecha' : 'hechas'} · {percent}%
        </span>
      </div>
      <Progress
        value={percent}
        aria-labelledby="task-progress-label"
        aria-valuetext={`${percent}% hecho: ${done} de ${total}`}
      />
    </div>
  )
}
