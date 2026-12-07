/*
 *  Copyright 2024 Purna sai kiran Ponnam
 *
 *  Licensed under the Apache License, Version 2.0 (the "License");
 *  you may not use this file except in compliance with the License.
 *  You may obtain a copy of the License at
 *
 *      http://www.apache.org/licenses/LICENSE-2.0
 *
 *  Unless required by applicable law or agreed to in writing, software
 *  distributed under the License is distributed on an "AS IS" BASIS,
 *  WITHOUT WARRANTIES OR CONDITIONS OF ANY KIND, either express or implied.
 *  See the License for the specific language governing permissions and
 *  limitations under the License.
 */
package com.ponsportfolio.ponsportfolio.core.models;

import org.apache.sling.api.resource.Resource;
import org.junit.jupiter.api.BeforeEach;
import org.junit.jupiter.api.Test;
import org.junit.jupiter.api.extension.ExtendWith;

import io.wcm.testing.mock.aem.junit5.AemContext;
import io.wcm.testing.mock.aem.junit5.AemContextExtension;

import static org.junit.jupiter.api.Assertions.assertEquals;
import static org.junit.jupiter.api.Assertions.assertNotNull;

/**
 * JUnit test verifying the HeroModel
 */
@ExtendWith(AemContextExtension.class)
class HeroModelTest {

    private final AemContext context = new AemContext();

    private HeroModel hero;

    @BeforeEach
    public void setup() {
        Resource resource = context.create().resource("/content/hero", "sling:resourceType", "ponsportfolio/components/hero");
        context.currentResource(resource);

        hero = resource.adaptTo(HeroModel.class);
    }

    @Test
    void testHeroModel() {
        assertNotNull(hero);
    }

    @Test
    void testGetters() {
        context.currentResource().getValueMap().put("name", "Test Name");
        context.currentResource().getValueMap().put("title", "Test Title");
        context.currentResource().getValueMap().put("subtitle", "Test Subtitle");
        context.currentResource().getValueMap().put("ctaText", "Test CTA");
        context.currentResource().getValueMap().put("ctaLink", "/test");
        context.currentResource().getValueMap().put("secondaryCtaText", "Secondary");
        context.currentResource().getValueMap().put("secondaryCtaLink", "/secondary");
        context.currentResource().getValueMap().put("profileImage", "/image.jpg");
        context.currentResource().getValueMap().put("linkedinUrl", "https://linkedin.com");
        context.currentResource().getValueMap().put("githubUrl", "https://github.com");
        context.currentResource().getValueMap().put("twitterUrl", "https://twitter.com");
        context.currentResource().getValueMap().put("email", "test@test.com");

        assertEquals("Test Name", hero.getName());
        assertEquals("Test Title", hero.getTitle());
        assertEquals("Test Subtitle", hero.getSubtitle());
        assertEquals("Test CTA", hero.getCtaText());
        assertEquals("/test", hero.getCtaLink());
        assertEquals("Secondary", hero.getSecondaryCtaText());
        assertEquals("/secondary", hero.getSecondaryCtaLink());
        assertEquals("/image.jpg", hero.getProfileImage());
        assertEquals("https://linkedin.com", hero.getLinkedinUrl());
        assertEquals("https://github.com", hero.getGithubUrl());
        assertEquals("https://twitter.com", hero.getTwitterUrl());
        assertEquals("test@test.com", hero.getEmail());
    }
}