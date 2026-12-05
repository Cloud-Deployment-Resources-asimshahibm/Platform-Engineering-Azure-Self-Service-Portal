import { createFrontendModule } from '@backstage/frontend-plugin-api';
import { SignInPageBlueprint } from '@backstage/plugin-app-react';
import { SignInPage } from '@backstage/core-components';
import { githubAuthApiRef } from '@backstage/core-plugin-api';

/**
 * GitHub sign-in for the POC portal. The same GitHub session is reused by
 * Software Templates (RepoUrlPicker requestUserCredentials), so repositories,
 * pull requests and workflow runs are created *as the signed-in user*.
 * Production: swap in the Microsoft Entra ID / Okta provider and keep GitHub
 * as a secondary provider for template credentials.
 */
const githubSignInPage = SignInPageBlueprint.make({
  params: {
    loader: async () => props => (
      <SignInPage
        {...props}
        provider={{
          id: 'github-auth-provider',
          title: 'GitHub',
          message: 'Sign in with your GitHub account (organisation members only)',
          apiRef: githubAuthApiRef,
        }}
      />
    ),
  },
});

export const signInModule = createFrontendModule({
  pluginId: 'app',
  extensions: [githubSignInPage],
});
