import { Progress } from 'radix-ui'
import type { Task } from '@/lib/types'

type TaskProgressProps = {
  /** Las tareas que se están pintando, ni una más. No admite una lista vacía. */
  tasks: readonly Task[]
}

/**
 * Qué parte de las tareas a la vista está hecha. El porcentaje se deriva en
 * cada pintado de las mismas filas que van debajo, así que no hay un estado
 * propio que pueda quedarse atrás.
 */
export function TaskProgress({ tasks }: TaskProgressProps) {
  const done = tasks.filter((task) => task.status === 'done').length
  // Hacia abajo: un 100 % redondeado con algo sin hacer sería mentira.
  const percentage = Math.floor((done / tasks.length) * 100)
  const label = `${done} de ${tasks.length} tareas visibles completadas`

  return (
    <div className="mb-3 grid gap-2">
      <div className="text-muted-foreground flex justify-between gap-4 text-sm">
        <span>{label}</span>
        <span aria-hidden="true">{percentage} %</span>
      </div>
      <Progress.Root
        value={percentage}
        aria-label="Tareas visibles completadas"
        className="bg-primary/20 h-2 overflow-hidden rounded-full"
      >
        <Progress.Indicator
          className="h-full bg-[#2563EB] transition-[width]"
          style={{ width: `${percentage}%` }}
        />
      </Progress.Root>
    </div>
  )
}
