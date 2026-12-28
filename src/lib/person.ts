import { site } from './site';
/** Tells search engines who this site is about. */
export const person = {
  '@context': 'https://schema.org', '@type': 'Person', name: site.name, url: 'https://sudharshanraoallu.com/', email: `mailto:${site.email}`,
  description: site.description, affiliation: { '@type': 'CollegeOrUniversity', name: 'New York University' },
  alumniOf: { '@type': 'CollegeOrUniversity', name: 'National Institute of Technology Sikkim' },
  knowsAbout: ['ML systems', 'LLM serving', 'GPU power and performance', 'vLLM', 'Kubernetes', 'Vector search', 'AI agents'],
  sameAs: [site.github, site.linkedin],
};
