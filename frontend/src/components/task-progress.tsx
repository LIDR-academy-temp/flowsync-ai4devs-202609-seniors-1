import { Progress } from '@/components/ui/progress'

type TaskProgressProps = {
  /** Tareas de la vista que están en `done`. */
  done: number
  /** Tareas de la vista, contando las que han salido de ella al cerrarse. */
  total: number
}

/**
 * Qué parte de lo que se está viendo ya está hecho. El número va escrito
 * además de dibujado: una barra sola no dice si son 3 de 4 o 300 de 400.
 */
export function TaskProgress({ done, total }: TaskProgressProps) {
  const percent = total > 0 ? Math.round((done / total) * 100) : 0

  return (
    <div className="bg-background mb-6 grid gap-2 rounded-lg border p-4">
      <div className="flex items-baseline justify-between gap-4 text-sm">
        <span className="font-medium">
          {done} de {total} {total === 1 ? 'hecha' : 'hechas'}
        </span>
        <span className="text-muted-foreground tabular-nums">{percent} %</span>
      </div>
      <Progress
        value={percent}
        aria-label="Tareas hechas en esta vista"
        className="[&>[data-slot=progress-indicator]]:bg-[#2563EB]"
      />
    </div>
  )
}
