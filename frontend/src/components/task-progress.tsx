import { Progress } from '@/components/ui/progress'
import type { Task } from '@/lib/types'

type TaskProgressProps = {
  /** Las tareas que se están viendo, no las que trajo la API. */
  tasks: readonly Task[]
}

/**
 * Qué parte de lo que se está viendo está hecha. Cuenta solo la vista actual:
 * con la vista por defecto (pendientes y en curso) marcará 0 % y con el filtro
 * «Hecho» marcará 100 %, porque cada vista solo contiene lo que contiene.
 *
 * Sin tareas no se pinta: «0 de 0» no es un progreso, es una barra vacía que
 * parecería decir que no se ha hecho nada.
 */
export function TaskProgress({ tasks }: TaskProgressProps) {
  if (tasks.length === 0) return null

  const done = tasks.filter((task) => task.status === 'done').length
  const percent = Math.round((done / tasks.length) * 100)

  return (
    <div className="mb-3">
      <div className="text-muted-foreground mb-1.5 flex justify-between text-sm">
        <span id="task-progress-label">
          {done} de {tasks.length} {tasks.length === 1 ? 'hecha' : 'hechas'}
        </span>
        <span aria-hidden="true">{percent} %</span>
      </div>
      <Progress value={percent} aria-labelledby="task-progress-label" />
    </div>
  )
}
