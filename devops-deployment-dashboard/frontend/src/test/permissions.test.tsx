import { canDeploy, canManageInfra, canManageUsers } from '../features/auth/permissions';

describe('permissions', () => {
  it('hides deploy for viewers', () => {
    expect(canDeploy('viewer')).toBe(false);
    expect(canDeploy('developer')).toBe(true);
    expect(canDeploy('admin')).toBe(true);
  });

  it('restricts user and infra management to admins', () => {
    expect(canManageUsers('developer')).toBe(false);
    expect(canManageInfra('viewer')).toBe(false);
    expect(canManageInfra('admin')).toBe(true);
  });
});
