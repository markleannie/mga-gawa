import type { Role } from '../../types';

export function canDeploy(role: Role | undefined): boolean {
  return role === 'admin' || role === 'developer';
}

export function canManageInfra(role: Role | undefined): boolean {
  return role === 'admin';
}

export function canManageUsers(role: Role | undefined): boolean {
  return role === 'admin';
}

export function canReadAudit(role: Role | undefined): boolean {
  return role === 'admin';
}
