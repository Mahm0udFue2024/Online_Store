
package com.onlinestore.controller;

import com.onlinestore.dao.CategoryDAO;
import com.onlinestore.model.Category;
import com.onlinestore.model.User;
import com.onlinestore.model.enums.Role;

import jakarta.servlet.RequestDispatcher;
import jakarta.servlet.http.HttpServletRequest;
import jakarta.servlet.http.HttpServletResponse;
import jakarta.servlet.http.HttpSession;

import org.junit.jupiter.api.BeforeEach;
import org.junit.jupiter.api.Test;
import org.mockito.MockedConstruction;

import java.sql.SQLException;
import java.util.List;

import static org.mockito.Mockito.*;

public class CategoryControllerTest {

    private HttpServletRequest request;
    private HttpServletResponse response;
    private HttpSession session;
    private RequestDispatcher dispatcher;

    @BeforeEach
    void setUp() {

        request = mock(HttpServletRequest.class);

        response = mock(HttpServletResponse.class);

        session = mock(HttpSession.class);

        dispatcher = mock(RequestDispatcher.class);
    }

    private void loginAs(Role role) {

        User user = new User();

        user.setId(10);
        user.setRole(role);
        user.setActive(true);

        when(request.getSession(false))
                .thenReturn(session);

        when(session.getAttribute("loggedInUser"))
                .thenReturn(user);
    }

    private void prepareDispatcher() {

        when(request.getRequestDispatcher(
                "/views/admin/category-management.jsp"
        )).thenReturn(dispatcher);
    }

    // TEST 1: CUSTOMER CANNOT ACCESS CATEGORIES
    @Test
    void testCustomerCannotAccessCategories() throws Exception {

        loginAs(Role.CUSTOMER);

        CategoryController controller =
                new CategoryController();

        controller.doGet(request, response);

        verify(response).sendError(403, "Access denied.");
    }

    // TEST 2: DELIVERY USER CANNOT ACCESS CATEGORIES
    @Test
    void testDeliveryCannotAccessCategories() throws Exception {

        loginAs(Role.DELIVERY);

        CategoryController controller =
                new CategoryController();

        controller.doGet(request, response);

        verify(response).sendError(403, "Access denied.");
    }

    // TEST 3: ACCESS CATEGORIES WITHOUT LOGIN
    @Test
    void testCategoriesWithoutLogin() throws Exception {

        when(request.getSession(false))
                .thenReturn(null);

        CategoryController controller =
                new CategoryController();

        controller.doGet(request, response);

        verify(response).sendError(403, "Access denied.");
    }

    // TEST 4: ADMIN CAN VIEW CATEGORIES
    @Test
    void testAdminCanViewCategories() throws Exception {

        loginAs(Role.ADMIN);

        prepareDispatcher();

        Category category =
                new Category(1, "Electronics", "Electronic products");

        List<Category> categories = List.of(category);

        try (MockedConstruction<CategoryDAO> mockedDAO =
                     mockConstruction(
                             CategoryDAO.class,
                             (mock, context) -> {

                                 when(mock.findAll())
                                         .thenReturn(categories);
                             }
                     )) {

            CategoryController controller =
                    new CategoryController();

            controller.init();

            controller.doGet(request, response);

            verify(request).setAttribute(
                    "categories", categories
            );

            verify(request).setAttribute(
                    "totalCategories", 1
            );

            verify(dispatcher).forward(request, response);
        }
    }

    // TEST 5: MANAGER CAN VIEW EMPTY CATEGORIES
    @Test
    void testManagerCanViewEmptyCategories() throws Exception {

        loginAs(Role.MANAGER);

        prepareDispatcher();

        List<Category> categories = List.of();

        try (MockedConstruction<CategoryDAO> mockedDAO =
                     mockConstruction(
                             CategoryDAO.class,
                             (mock, context) -> {

                                 when(mock.findAll())
                                         .thenReturn(categories);
                             }
                     )) {

            CategoryController controller =
                    new CategoryController();

            controller.init();

            controller.doGet(request, response);

            verify(request).setAttribute(
                    "categories", categories
            );

            verify(request).setAttribute(
                    "totalCategories", 0
            );

            verify(dispatcher).forward(request, response);
        }
    }

    // TEST 6: CREATE CATEGORY SUCCESSFULLY
    @Test
    void testCreateCategorySuccessfully() throws Exception {

        loginAs(Role.ADMIN);

        when(request.getParameter("action"))
                .thenReturn("create");

        when(request.getParameter("name"))
                .thenReturn("Electronics");

        when(request.getParameter("description"))
                .thenReturn("Electronic products");

        when(request.getContextPath())
                .thenReturn("/OnlineStore");

        try (MockedConstruction<CategoryDAO> mockedDAO =
                     mockConstruction(
                             CategoryDAO.class,
                             (mock, context) -> {

                                 when(mock.findAll())
                                         .thenReturn(List.of());

                                 when(mock.save(any(Category.class)))
                                         .thenReturn(true);
                             }
                     )) {

            CategoryController controller =
                    new CategoryController();

            controller.init();

            controller.doPost(request, response);

            CategoryDAO dao =
                    mockedDAO.constructed().get(0);

            verify(dao).save(argThat(category ->
                    category.getName().equals("Electronics")
                    && category.getDescription()
                               .equals("Electronic products")
            ));

            verify(response).sendRedirect(
                    "/OnlineStore/admin/categories?message=created"
            );
        }
    }

    // TEST 7: CREATE CATEGORY WITH EMPTY NAME
    @Test
    void testCreateCategoryWithEmptyName() throws Exception {

        loginAs(Role.ADMIN);

        prepareDispatcher();

        when(request.getParameter("action"))
                .thenReturn("create");

        when(request.getParameter("name"))
                .thenReturn("");

        when(request.getParameter("description"))
                .thenReturn("Test description");

        try (MockedConstruction<CategoryDAO> mockedDAO =
                     mockConstruction(
                             CategoryDAO.class,
                             (mock, context) -> {

                                 when(mock.findAll())
                                         .thenReturn(List.of());
                             }
                     )) {

            CategoryController controller =
                    new CategoryController();

            controller.init();

            controller.doPost(request, response);

            CategoryDAO dao =
                    mockedDAO.constructed().get(0);

            verify(dao, never()).save(any(Category.class));

            verify(request).setAttribute(
                    "formError",
                    "Category name must contain 1 to 100 characters."
            );

            verify(dispatcher).forward(request, response);
        }
    }

    // TEST 8: CREATE DUPLICATE CATEGORY
    @Test
    void testCreateDuplicateCategory() throws Exception {

        loginAs(Role.ADMIN);

        prepareDispatcher();

        Category existing =
                new Category(1, "Electronics", "Existing category");

        when(request.getParameter("action"))
                .thenReturn("create");

        when(request.getParameter("name"))
                .thenReturn("electronics");

        when(request.getParameter("description"))
                .thenReturn("New category");

        try (MockedConstruction<CategoryDAO> mockedDAO =
                     mockConstruction(
                             CategoryDAO.class,
                             (mock, context) -> {

                                 when(mock.findAll())
                                         .thenReturn(List.of(existing));
                             }
                     )) {

            CategoryController controller =
                    new CategoryController();

            controller.init();

            controller.doPost(request, response);

            CategoryDAO dao =
                    mockedDAO.constructed().get(0);

            verify(dao, never()).save(any(Category.class));

            verify(request).setAttribute(
                    "formError",
                    "Category name already exists."
            );

            verify(dispatcher).forward(request, response);
        }
    }

    // TEST 9: CATEGORY DESCRIPTION EXCEEDS MAXIMUM LENGTH
    @Test
    void testInvalidCategoryDescription() throws Exception {

        loginAs(Role.ADMIN);

        prepareDispatcher();

        String description = "A".repeat(501);

        when(request.getParameter("action"))
                .thenReturn("create");

        when(request.getParameter("name"))
                .thenReturn("Electronics");

        when(request.getParameter("description"))
                .thenReturn(description);

        try (MockedConstruction<CategoryDAO> mockedDAO =
                     mockConstruction(
                             CategoryDAO.class,
                             (mock, context) -> {

                                 when(mock.findAll())
                                         .thenReturn(List.of());
                             }
                     )) {

            CategoryController controller =
                    new CategoryController();

            controller.init();

            controller.doPost(request, response);

            CategoryDAO dao =
                    mockedDAO.constructed().get(0);

            verify(dao, never()).save(any(Category.class));

            verify(request).setAttribute(
                    "formError",
                    "Description must not exceed 500 characters."
            );

            verify(dispatcher).forward(request, response);
        }
    }

    // TEST 10: LOAD CATEGORY FOR EDITING
    @Test
    void testLoadCategoryForEditing() throws Exception {

        loginAs(Role.ADMIN);

        prepareDispatcher();

        Category category =
                new Category(1, "Electronics", "Electronic products");

        when(request.getParameter("action"))
                .thenReturn("edit");

        when(request.getParameter("id"))
                .thenReturn("1");

        try (MockedConstruction<CategoryDAO> mockedDAO =
                     mockConstruction(
                             CategoryDAO.class,
                             (mock, context) -> {

                                 when(mock.findById(1))
                                         .thenReturn(category);

                                 when(mock.findAll())
                                         .thenReturn(List.of(category));
                             }
                     )) {

            CategoryController controller =
                    new CategoryController();

            controller.init();

            controller.doGet(request, response);

            verify(request).setAttribute(
                    "editCategory", category
            );

            verify(dispatcher).forward(request, response);
        }
    }

    // TEST 11: UPDATE CATEGORY SUCCESSFULLY
    @Test
    void testUpdateCategorySuccessfully() throws Exception {

        loginAs(Role.MANAGER);

        Category existing =
                new Category(1, "Electronics", "Old description");

        when(request.getParameter("action"))
                .thenReturn("update");

        when(request.getParameter("categoryId"))
                .thenReturn("1");

        when(request.getParameter("name"))
                .thenReturn("Technology");

        when(request.getParameter("description"))
                .thenReturn("Updated description");

        when(request.getContextPath())
                .thenReturn("/OnlineStore");

        try (MockedConstruction<CategoryDAO> mockedDAO =
                     mockConstruction(
                             CategoryDAO.class,
                             (mock, context) -> {

                                 when(mock.findById(1))
                                         .thenReturn(existing);

                                 when(mock.findAll())
                                         .thenReturn(List.of(existing));

                                 when(mock.update(any(Category.class)))
                                         .thenReturn(true);
                             }
                     )) {

            CategoryController controller =
                    new CategoryController();

            controller.init();

            controller.doPost(request, response);

            CategoryDAO dao =
                    mockedDAO.constructed().get(0);

            verify(dao).update(argThat(category ->
                    category.getId() == 1
                    && category.getName().equals("Technology")
                    && category.getDescription()
                               .equals("Updated description")
            ));

            verify(response).sendRedirect(
                    "/OnlineStore/admin/categories?message=updated"
            );
        }
    }

    // TEST 12: DELETE CATEGORY SUCCESSFULLY
    @Test
    void testDeleteCategorySuccessfully() throws Exception {

        loginAs(Role.ADMIN);

        Category category =
                new Category(1, "Electronics", "Electronic products");

        when(request.getParameter("action"))
                .thenReturn("delete");

        when(request.getParameter("categoryId"))
                .thenReturn("1");

        when(request.getContextPath())
                .thenReturn("/OnlineStore");

        try (MockedConstruction<CategoryDAO> mockedDAO =
                     mockConstruction(
                             CategoryDAO.class,
                             (mock, context) -> {

                                 when(mock.findById(1))
                                         .thenReturn(category);

                                 when(mock.delete(1))
                                         .thenReturn(true);
                             }
                     )) {

            CategoryController controller =
                    new CategoryController();

            controller.init();

            controller.doPost(request, response);

            CategoryDAO dao =
                    mockedDAO.constructed().get(0);

            verify(dao).delete(1);

            verify(response).sendRedirect(
                    "/OnlineStore/admin/categories?message=deleted"
            );
        }
    }

    
    // TEST 14: INVALID CATEGORY ACTION
    @Test
    void testInvalidCategoryAction() throws Exception {

        loginAs(Role.ADMIN);

        when(request.getParameter("action"))
                .thenReturn("invalidAction");

        CategoryController controller =
                new CategoryController();

        controller.doPost(request, response);

        verify(response).sendError(400, "Invalid action.");
    }
}
