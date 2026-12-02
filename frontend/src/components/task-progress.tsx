import { Progress } from '@/components/ui/progress'
import type { Task } from '@/lib/types'

type TaskProgressProps = {
  /** Las tareas que se están viendo, no las que trajo la API. */
  tasks: readonly Task[]
}

/**
 * Qué parte de las tareas que se ven ahora mismo está hecha. Se calcula sobre
 * la vista y no sobre todo el equipo: con otro filtro, el número cambia. Sin
 * tareas no hay porcentaje que dar (dividiría entre cero), así que no pinta.
 */
export function TaskProgress({ tasks }: TaskProgressProps) {
  if (tasks.length === 0) return null

  const done = tasks.filter((task) => task.status === 'done').length
  const percent = Math.round((done / tasks.length) * 100)

  return (
    <div className="bg-background mb-4 grid gap-2 rounded-lg border p-4">
      <div className="flex items-baseline justify-between text-sm">
        <span className="font-medium">Progreso</span>
        <span className="text-muted-foreground">
          {done} de {tasks.length} hechas · {percent}%
        </span>
      </div>
      <Progress value={percent} aria-label="Porcentaje de tareas hechas" />
    </div>
  )
}
