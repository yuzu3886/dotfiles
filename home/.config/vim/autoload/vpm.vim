vim9script

const VPM_DIR: string = expand('~/.cache/vpm')
const AFTER_INDEX: number = ((): number => {
  const rtp = &runtimepath->split(',')
  const idx = match(rtp, '\C[/\\]after$')
  return idx < 0 ? 0 : idx - len(rtp)
})()

var plugins: dict<dict<any>> = {}

def Normalize(path: string): string
  return path->expand()->fnamemodify(':p')->resolve()->substitute('[/\\]\+$', '', '')
enddef

def InsertPath(dir: string)
  if !isdirectory(dir)
    return
  endif
  final rtp = &runtimepath->split(',')
  const entry = fnamemodify(dir, ':~')
  const vimruntime = Normalize($VIMRUNTIME)
  const idx = rtp->indexof((_, p) => Normalize(p) == vimruntime)
  insert(rtp, entry, idx >= 0 ? idx : len(rtp) + AFTER_INDEX)
  if isdirectory($'{dir}/after')
    insert(rtp, $'{entry}/after', len(rtp) + AFTER_INDEX)
  endif
  &runtimepath = join(rtp, ',')
enddef

def RemotePlugin(src: string, opt: dict<any>): dict<any>
  final plugin = copy(opt)->extend({ src: src })
  if get(plugin, 'name', '') == ''
    plugin.name = src->split('/')[-1]->substitute('\.git$', '', '')
  endif
  plugin.dir = $'{VPM_DIR}/{plugin.name}'
  return plugin
enddef

export def Add(src: string, opt: dict<any> = {})
  final plugin = src =~# '\v^(https|git)'
    ? RemotePlugin(src, opt)
    : { src: '', name: src->split('/')[-1], dir: Normalize(src) }
  InsertPath(plugin.dir)
  plugins[plugin.name] = plugin
enddef

const MAX_JOBS: number = 4
var queue: list<dict<any>> = []
var running: number = 0
var changed: bool = false

def Head(dir: string): string
  return system(['git', '-C', dir, 'rev-parse', 'HEAD'])->trim()
enddef

def Finish(ctx: dict<any>)
  ctx.pending -= 1
  if ctx.pending > 0
    return
  endif
  if ctx.status != 0
    echomsg $'error: {ctx.plugin.name}: {ctx.err->join(" ")}'
  elseif ctx.install || Head(ctx.plugin.dir) != ctx.head
    const doc = $'{ctx.plugin.dir}/doc'
    if isdirectory(doc)
      try
        execute 'helptags' fnameescape(doc)
      catch
        echomsg $'error: {ctx.plugin.name}: {v:exception}'
      endtry
    endif
    echomsg $'{ctx.install ? "installed" : "updated"}: {ctx.plugin.name}'
    changed = true
  endif
  running -= 1
  Next()
enddef

def OnErr(ctx: dict<any>, _: channel, msg: string)
  add(ctx.err, msg)
enddef

def OnClose(ctx: dict<any>, _: channel)
  Finish(ctx)
enddef

def OnExit(ctx: dict<any>, _: job, status: number)
  ctx.status = status
  Finish(ctx)
enddef

def Next()
  while running < MAX_JOBS && !empty(queue)
    const plugin = remove(queue, 0)
    const install = !isdirectory(plugin.dir)
    final ctx = {
      plugin: plugin,
      install: install,
      head: install ? '' : Head(plugin.dir),
      err: [],
      status: 0,
      pending: 2,
    }
    const cmd = install
      ? ['git', 'clone', '--depth', '1', plugin.src, plugin.dir]
      : ['git', '-C', plugin.dir, 'pull', '--ff-only']
    running += 1
    const job = job_start(cmd, {
      out_io: 'null',
      env: { GIT_TERMINAL_PROMPT: '0' },
      err_cb: function(OnErr, [ctx]),
      close_cb: function(OnClose, [ctx]),
      exit_cb: function(OnExit, [ctx]),
    })
    if job_status(job) == 'fail'
      running -= 1
      echomsg $'error: {plugin.name}: failed to start {cmd[0]}'
    endif
  endwhile
  if running == 0
    echomsg $'vpm: done{changed ? " (restart Vim to apply changes)" : ""}'
  endif
enddef

export def Update()
  if running > 0
    echomsg 'vpm: already running'
    return
  endif
  changed = false
  queue = plugins->values()->filter((_, p) => !empty(p.src))
  Next()
enddef

export def Check(): bool
  return plugins->values()->indexof((_, p) => !empty(p.src) && !isdirectory(p.dir)) >= 0
enddef

export def Has(name: string): bool
  const dir = get(plugins, name, { dir: '' }).dir
  return isdirectory(dir) && &runtimepath->split(',')->index(fnamemodify(dir, ':~')) >= 0
enddef
