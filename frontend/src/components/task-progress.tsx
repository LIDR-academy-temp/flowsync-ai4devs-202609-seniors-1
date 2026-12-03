import type { Task } from '@/lib/types'

/**
 * Qué parte de las tareas que se están viendo está hecha. Recibe las visibles,
 * no todas: la barra habla de lo que hay en pantalla.
 */
export function TaskProgress({ tasks }: { tasks: readonly Task[] }) {
  const total = tasks.length
  if (total === 0) return null

  const done = tasks.filter((task) => task.status === 'done').length
  const percent = Math.round((done / total) * 100)

  return (
    <div className="mb-3">
      <div className="text-muted-foreground mb-1 flex justify-between text-xs">
        <span>
          {done} de {total} {total === 1 ? 'tarea hecha' : 'tareas hechas'}
        </span>
        <span>{percent}%</span>
      </div>
      <div
        role="progressbar"
        aria-label="Tareas hechas entre las visibles"
        aria-valuemin={0}
        aria-valuemax={100}
        aria-valuenow={percent}
        className="bg-muted h-2 overflow-hidden rounded-full"
      >
        <div
          className="h-full bg-[#1D4ED8] transition-[width]"
          style={{ width: `${percent}%` }}
        />
      </div>
    </div>
  )
}
