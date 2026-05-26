class DesktopAdminAccount {
  const DesktopAdminAccount({required this.email, this.displayName});

  final String email;
  final String? displayName;
}

const desktopAdminAccounts = <DesktopAdminAccount>[
  DesktopAdminAccount(
    email: 'edgardopatrimonio16@gmail.com',
    displayName: 'Edgardo Patrimonio',
  ),
];

bool isAuthorizedDesktopAdminEmail(String? email) {
  final normalizedEmail = email?.trim().toLowerCase();
  if (normalizedEmail == null || normalizedEmail.isEmpty) {
    return false;
  }

  return desktopAdminAccounts.any(
    (account) => account.email.trim().toLowerCase() == normalizedEmail,
  );
}
