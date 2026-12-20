import type { EngineInterface } from 'claude-code'
import { type Change, join, parseGit, parseNumstat } from './tree'

export type GitScan = { dir: string; git: Record<string, string>; ignored: string[]; untrackedDirs: string[]; diff: Record<string, [number, number]>; files: Record<string, Change> }

const ENV = { GIT_OPTIONAL_LOCKS: '0', GIT_NO_LAZY_FETCH: '1', GIT_ALLOW_PROTOCOL: 'none' }
const FILTERS_OFF = ['clean=', 'smudge=', 'process=', 'required=false']

export async function gitAt($: EngineInterface, dir: string): Promise<{ top: string; prefix: string } | null> {
  const run = await $.process.run(['git', '-C', dir, 'rev-parse', '--show-prefix', '--show-toplevel'], { timeoutMs: 10_000 })
  if (run.exitCode !== 0) return null
  const [prefix = '', toplevel = ''] = run.stdout.split('\n')
  return { top: toplevel.trim(), prefix: prefix.trim() }
}

async function filtersOff($: EngineInterface, dir: string): Promise<string[] | null> {
  const run = await $.process.run(['git', '-C', dir, 'config', '--null', '--name-only', '--get-regexp', '^filter\\..*\\.'], { timeoutMs: 10_000 })
  if (run.exitCode === 1) return []
  if (run.exitCode !== 0) return null
  const drivers = new Set(run.stdout.split('\0').filter(Boolean).map(key => key.slice('filter.'.length, key.lastIndexOf('.'))))
  if ([...drivers].some(driver => !driver || driver.includes('='))) return null
  return [...drivers].flatMap(driver => FILTERS_OFF.flatMap(setting => ['-c', `filter.${driver}.${setting}`]))
}

export async function scanGit($: EngineInterface, dir: string, prefix: string): Promise<GitScan | null> {
  const off = await filtersOff($, dir)
  if (!off) return null
  const git = (args: string[]) => $.process.run(['git', '--no-optional-locks', '-c', 'core.fsmonitor=false', ...off, '-C', dir, ...args], { timeoutMs: 20_000, env: ENV })
  const run = await git(['status', '--porcelain=v1', '-z', '--ignored=traditional', '--untracked-files=normal', '--ignore-submodules=dirty', '--', '.'])
  if (run.exitCode !== 0) return null
  const parsed = parseGit(run.stdout, dir, prefix)
  const diff: Record<string, [number, number]> = {}
  const head = await git(['diff', 'HEAD', '--no-ext-diff', '--no-textconv', '--submodule=short', '--ignore-submodules=dirty', '--numstat', '-z', '--', '.'])
  if (head.exitCode === 0) parseNumstat(head.stdout, dir, prefix, diff)
  const files = { ...parsed.files }
  if (parsed.untrackedDirs.length) {
    const others = await git(['ls-files', '-o', '--exclude-standard', '-z', '--', ...parsed.untrackedDirs.map(d => d.slice(dir.length + 1) || '.')])
    if (others.exitCode === 0) for (const rel of others.stdout.split('\0').filter(Boolean)) files[join(dir, rel)] = 'new'
  }
  for (const path of Object.keys(diff)) if (files[path] === 'new') delete diff[path]
  return { dir, git: parsed.git, ignored: parsed.ignored, untrackedDirs: parsed.untrackedDirs, diff, files }
}
