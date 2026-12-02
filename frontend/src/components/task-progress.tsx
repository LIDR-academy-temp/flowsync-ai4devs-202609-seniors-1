import { Progress } from '@/components/ui/progress'
import type { Task } from '@/lib/types'

type TaskProgressProps = {
  /**
   * Las tareas que ha traído esta vista, incluidas las que se han marcado como
   * hechas mientras se estaba en ella. No son solo las visibles: con la vista
   * por defecto, que deja fuera las hechas, la barra marcaría siempre 0 %.
   */
  tasks: readonly Task[]
}

/**
 * La proporción de hechas dentro de lo cargado en esta vista. Empieza en lo que
 * trajo la carga y sube al marcar tareas como hechas, aunque salgan de la lista.
 */
export function TaskProgress({ tasks }: TaskProgressProps) {
  const total = tasks.length
  const done = tasks.filter((task) => task.status === 'done').length
  const percent = Math.round((done / total) * 100)

  return (
    <div className="mb-4 grid gap-1.5">
      <div className="flex items-baseline justify-between gap-4 text-sm">
        <span id="task-progress-label" className="font-medium">
          Progreso de esta vista
        </span>
        <span className="text-muted-foreground tabular-nums">
          {done} de {total} hechas · {percent} %
        </span>
      </div>
      <Progress
        value={percent}
        // El color se pone desde aquí y no tocando `ui/progress.tsx`, que es
        // del generador: el carril y el relleno, por su `data-slot`.
        className="bg-progress/20 [&>[data-slot=progress-indicator]]:bg-progress"
        aria-labelledby="task-progress-label"
        aria-valuetext={`${done} de ${total} tareas hechas`}
      />
    </div>
  )
}
