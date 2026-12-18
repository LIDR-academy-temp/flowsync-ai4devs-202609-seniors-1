import Task from '#models/task'
import User from '#models/user'
import { test } from '@japa/runner'
import testUtils from '@adonisjs/core/services/test_utils'

/**
 * Lo que cada tarea muestra de su responsable. Cubre los tres scenarios del
 * requisito «Lo que cada tarea muestra de su responsable» de
 * `openspec/specs/tasks/spec.md`: responsable identificable, la tarea que no
 * filtra datos de cuenta y el responsable sin nombre.
 */
test.group('Tasks | responsable', (group) => {
  group.each.setup(() => testUtils.db().withGlobalTransaction())

  const HOY = '2026-12-18'

  async function sesion(client: any) {
    await User.create({ fullName: 'Quien Mira', email: 'mira@example.com', password: 'secreto123' })

    const response = await client
      .post('/api/v1/auth/login')
      .json({ email: 'mira@example.com', password: 'secreto123' })

    return response.body().data.token as string
  }

  async function tareaDe(fullName: string | null, email: string) {
    const responsable = await User.create({ fullName, email, password: 'secreto123' })

    return Task.create({ title: 'Preparar la demo', status: 'pending', assigneeId: responsable.id })
  }

  test('el responsable de una tarea llega con su nombre y sus iniciales', async ({
    client,
    assert,
  }) => {
    const token = await sesion(client)
    const tarea = await tareaDe('Ada Lovelace', 'ada@example.com')

    const suelta = await client
      .get(`/api/v1/tasks/${tarea.id}?today=${HOY}`)
      .header('Authorization', `Bearer ${token}`)
    const lista = await client.get('/api/v1/tasks').header('Authorization', `Bearer ${token}`)

    suelta.assertStatus(200)
    lista.assertStatus(200)
    assert.equal(suelta.body().data.assignee.fullName, 'Ada Lovelace')
    assert.equal(suelta.body().data.assignee.initials, 'AL')
    assert.equal(lista.body().data[0].assignee.fullName, 'Ada Lovelace')
    assert.equal(lista.body().data[0].assignee.initials, 'AL')
  })

  test('el responsable de una tarea suelta no trae el email ni otro dato de la cuenta', async ({
    client,
    assert,
  }) => {
    const token = await sesion(client)
    const tarea = await tareaDe('Ada Lovelace', 'ada@example.com')

    const response = await client
      .get(`/api/v1/tasks/${tarea.id}?today=${HOY}`)
      .header('Authorization', `Bearer ${token}`)

    response.assertStatus(200)

    const assignee = response.body().data.assignee
    assert.notProperty(assignee, 'email')
    assert.notProperty(assignee, 'password')
    assert.notProperty(assignee, 'createdAt')
    assert.notProperty(assignee, 'updatedAt')
    assert.notInclude(JSON.stringify(response.body()), 'ada@example.com')
  })

  test('el responsable de una tarea en la lista no trae el email ni otro dato de la cuenta', async ({
    client,
    assert,
  }) => {
    const token = await sesion(client)
    await tareaDe('Ada Lovelace', 'ada@example.com')

    const response = await client.get('/api/v1/tasks').header('Authorization', `Bearer ${token}`)

    response.assertStatus(200)
    assert.lengthOf(response.body().data, 1)

    const assignee = response.body().data[0].assignee
    assert.notProperty(assignee, 'email')
    assert.notProperty(assignee, 'password')
    assert.notProperty(assignee, 'createdAt')
    assert.notProperty(assignee, 'updatedAt')
    assert.notInclude(JSON.stringify(response.body()), 'ada@example.com')
  })

  test('un responsable sin nombre llega con el nombre nulo y sus iniciales', async ({
    client,
    assert,
  }) => {
    const token = await sesion(client)
    const tarea = await tareaDe(null, 'ada@example.com')

    const suelta = await client
      .get(`/api/v1/tasks/${tarea.id}?today=${HOY}`)
      .header('Authorization', `Bearer ${token}`)
    const lista = await client.get('/api/v1/tasks').header('Authorization', `Bearer ${token}`)

    suelta.assertStatus(200)
    lista.assertStatus(200)
    assert.isNull(suelta.body().data.assignee.fullName)
    assert.equal(suelta.body().data.assignee.initials, 'AE')
    assert.isNull(lista.body().data[0].assignee.fullName)
    assert.equal(lista.body().data[0].assignee.initials, 'AE')
  })
})
