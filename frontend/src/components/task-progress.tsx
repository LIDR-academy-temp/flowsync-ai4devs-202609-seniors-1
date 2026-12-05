import { Progress } from '@/components/ui/progress'
import type { Task } from '@/lib/types'

type TaskProgressProps = {
  /** Las tareas que se están pintando en la lista, no todas las del equipo. */
  tasks: Task[]
}

export function TaskProgress({ tasks }: TaskProgressProps) {
  const doneCount = tasks.filter((task) => task.status === 'done').length
  const percentage =
    tasks.length > 0 ? Math.round((doneCount / tasks.length) * 100) : 0

  return (
    <div className="grid gap-2">
      <div className="flex items-baseline justify-between gap-4 text-sm">
        <span id="task-progress-label" className="font-medium">
          Tareas hechas
        </span>
        <span className="text-muted-foreground">
          {doneCount} de {tasks.length} · {percentage} %
        </span>
      </div>
      {/* `Progress` no pasa `value` a la raíz de Radix, que sin él se anuncia
          como indeterminada: `aria-valuenow` va a mano. */}
      <Progress
        className="bg-progress/20 *:data-[slot=progress-indicator]:bg-progress"
        value={percentage}
        aria-valuenow={percentage}
        aria-labelledby="task-progress-label"
        aria-valuetext={`${doneCount} de ${tasks.length} tareas hechas, ${percentage} %`}
      />
    </div>
  )
}
