package com.onlinestore.controller;

import com.onlinestore.dao.ProductDAO;
import com.onlinestore.dao.CategoryDAO;

import com.onlinestore.model.Product;
import com.onlinestore.model.Category;
import com.onlinestore.model.User;

import com.onlinestore.model.enums.Role;

import jakarta.servlet.http.HttpServletRequest;
import jakarta.servlet.http.HttpServletResponse;
import jakarta.servlet.http.HttpSession;

import org.junit.jupiter.api.BeforeEach;
import org.junit.jupiter.api.Test;

import org.mockito.MockedConstruction;

import java.util.List;

import static org.mockito.Mockito.*;
import static org.mockito.ArgumentMatchers.*;


public class ProductControllerTest {

    private HttpServletRequest request;
    private HttpServletResponse response;
    private HttpSession session;


    // ==========================================
    // SETUP
    // ==========================================

    @BeforeEach
    void setUp() {

        request = mock(HttpServletRequest.class);

        response = mock(HttpServletResponse.class);

        session = mock(HttpSession.class);
    }


    // ==========================================
    // TEST 1: PRODUCT NOT FOUND
    // ==========================================

    @Test
    void testProductNotFound() throws Exception {

        // Arrange

        when(request.getServletPath())
                .thenReturn("/products");

        when(request.getPathInfo())
                .thenReturn("/9999");

        try (MockedConstruction<ProductDAO> mockedProducts =
                     mockConstruction(
                             ProductDAO.class,
                             (mock, context) -> {

                                 when(mock.findById(9999))
                                         .thenReturn(null);
                             }
                     )) {

            ProductController controller =
                    new ProductController();

            controller.init();

            // Act

            controller.doGet(request, response);

            // Assert

            verify(response).sendError(
                    HttpServletResponse.SC_NOT_FOUND
            );
        }
    }


    // ==========================================
    // TEST 2: CUSTOMER CANNOT ACCESS MANAGEMENT
    // ==========================================

    @Test
    void testCustomerCannotAccessProductManagement()
            throws Exception {

        // Arrange

        ProductController controller =
                new ProductController();

        User customer = new User();

        customer.setId(10);
        customer.setRole(Role.CUSTOMER);

        when(request.getServletPath())
                .thenReturn("/admin/products");

        when(request.getSession(false))
                .thenReturn(session);

        when(session.getAttribute("loggedInUser"))
                .thenReturn(customer);

        // Act

        controller.doGet(request, response);

        // Assert

        verify(response).sendError(
                HttpServletResponse.SC_FORBIDDEN
        );
    }


    // ==========================================
    // TEST 3: INVALID PRODUCT ID
    // ==========================================

    @Test
    void testInvalidProductId() throws Exception {

        // Arrange

        ProductController controller =
                new ProductController();

        when(request.getServletPath())
                .thenReturn("/products");

        when(request.getPathInfo())
                .thenReturn("/abc");

        // Act

        controller.doGet(request, response);

        // Assert

        verify(response).sendError(
                HttpServletResponse.SC_NOT_FOUND
        );
    }


    // ==========================================
    // TEST 4: CUSTOMER CANNOT CREATE PRODUCT
    // ==========================================

    @Test
    void testCustomerCannotCreateProduct()
            throws Exception {

        // Arrange

        ProductController controller =
                new ProductController();

        User customer = new User();

        customer.setId(10);
        customer.setRole(Role.CUSTOMER);

        when(request.getServletPath())
                .thenReturn("/admin/products");

        when(request.getSession(false))
                .thenReturn(session);

        when(session.getAttribute("loggedInUser"))
                .thenReturn(customer);

        when(request.getParameter("action"))
                .thenReturn("create");

        // Act

        controller.doPost(request, response);

        // Assert

        verify(response).sendError(
                HttpServletResponse.SC_FORBIDDEN
        );
    }


    // ==========================================
    // TEST 5: INVALID PRODUCT ACTION
    // ==========================================

    @Test
    void testInvalidProductAction() throws Exception {

        // Arrange

        ProductController controller =
                new ProductController();

        User admin = new User();

        admin.setId(10);
        admin.setRole(Role.ADMIN);

        when(request.getServletPath())
                .thenReturn("/admin/products");

        when(request.getSession(false))
                .thenReturn(session);

        when(session.getAttribute("loggedInUser"))
                .thenReturn(admin);

        when(request.getParameter("action"))
                .thenReturn("duplicateProduct");

        when(request.getContextPath())
                .thenReturn("/OnlineStore");

        // Act

        controller.doPost(request, response);

        // Assert

        verify(response).sendRedirect(
                "/OnlineStore/admin/products"
                + "?error=Unknown+product+action."
        );
    }


    // ==========================================
    // TEST 6: CREATE PRODUCT WITH EMPTY NAME
    // ==========================================

    @Test
    void testCreateProductWithEmptyName()
            throws Exception {

        // Arrange

        ProductController controller =
                new ProductController();

        User admin = new User();

        admin.setId(10);
        admin.setRole(Role.ADMIN);

        when(request.getServletPath())
                .thenReturn("/admin/products");

        when(request.getSession(false))
                .thenReturn(session);

        when(session.getAttribute("loggedInUser"))
                .thenReturn(admin);

        when(request.getParameter("action"))
                .thenReturn("create");

        when(request.getParameter("name"))
                .thenReturn("");

        when(request.getParameter("categoryId"))
                .thenReturn("1");

        when(request.getContextPath())
                .thenReturn("/OnlineStore");

        // Act

        controller.doPost(request, response);

        // Assert

        verify(response).sendRedirect(
                "/OnlineStore/admin/products"
                + "?error=Product+name+must+contain+1+to+150+characters."
        );
    }


    // ==========================================
    // TEST 7: CREATE PRODUCT WITH INVALID PRICE
    // ==========================================

    @Test
    void testCreateProductWithInvalidPrice()
            throws Exception {

        // Arrange

        ProductController controller =
                new ProductController();

        User admin = new User();

        admin.setId(10);
        admin.setRole(Role.ADMIN);

        when(request.getServletPath())
                .thenReturn("/admin/products");

        when(request.getSession(false))
                .thenReturn(session);

        when(session.getAttribute("loggedInUser"))
                .thenReturn(admin);

        when(request.getParameter("action"))
                .thenReturn("create");

        when(request.getParameter("name"))
                .thenReturn("Laptop");

        when(request.getParameter("categoryId"))
                .thenReturn("1");

        when(request.getParameter("price"))
                .thenReturn("abc");

        when(request.getContextPath())
                .thenReturn("/OnlineStore");

        // Act

        controller.doPost(request, response);

        // Assert

        verify(response).sendRedirect(
                "/OnlineStore/admin/products"
                + "?error=Invalid+product+price."
        );
    }


    // ==========================================
    // TEST 8: CREATE PRODUCT WITH NEGATIVE PRICE
    // ==========================================

    @Test
    void testCreateProductWithNegativePrice()
            throws Exception {

        // Arrange

        ProductController controller =
                new ProductController();

        User admin = new User();

        admin.setId(10);
        admin.setRole(Role.ADMIN);

        when(request.getServletPath())
                .thenReturn("/admin/products");

        when(request.getSession(false))
                .thenReturn(session);

        when(session.getAttribute("loggedInUser"))
                .thenReturn(admin);

        when(request.getParameter("action"))
                .thenReturn("create");

        when(request.getParameter("name"))
                .thenReturn("Laptop");

        when(request.getParameter("categoryId"))
                .thenReturn("1");

        when(request.getParameter("price"))
                .thenReturn("-100");

        when(request.getContextPath())
                .thenReturn("/OnlineStore");

        // Act

        controller.doPost(request, response);

        // Assert

        verify(response).sendRedirect(
                "/OnlineStore/admin/products"
                + "?error=Product+price+must+be+greater+than+zero."
        );
    }


    // ==========================================
    // TEST 9: PRICE WITH TOO MANY DECIMAL PLACES
    // ==========================================

    @Test
    void testCreateProductWithInvalidDecimalPrice()
            throws Exception {

        // Arrange

        ProductController controller =
                new ProductController();

        User admin = new User();

        admin.setId(10);
        admin.setRole(Role.ADMIN);

        when(request.getServletPath())
                .thenReturn("/admin/products");

        when(request.getSession(false))
                .thenReturn(session);

        when(session.getAttribute("loggedInUser"))
                .thenReturn(admin);

        when(request.getParameter("action"))
                .thenReturn("create");

        when(request.getParameter("name"))
                .thenReturn("Laptop");

        when(request.getParameter("categoryId"))
                .thenReturn("1");

        when(request.getParameter("price"))
                .thenReturn("1500.999");

        when(request.getContextPath())
                .thenReturn("/OnlineStore");

        // Act

        controller.doPost(request, response);

        // Assert

        verify(response).sendRedirect(
                "/OnlineStore/admin/products"
                + "?error=Product+price+cannot+have+more+than+two+decimal+places."
        );
    }


    // ==========================================
    // TEST 10: INVALID CATEGORY ID
    // ==========================================

    @Test
    void testCreateProductWithInvalidCategoryId()
            throws Exception {

        // Arrange

        ProductController controller =
                new ProductController();

        User admin = new User();

        admin.setId(10);
        admin.setRole(Role.ADMIN);

        when(request.getServletPath())
                .thenReturn("/admin/products");

        when(request.getSession(false))
                .thenReturn(session);

        when(session.getAttribute("loggedInUser"))
                .thenReturn(admin);

        when(request.getParameter("action"))
                .thenReturn("create");

        when(request.getParameter("name"))
                .thenReturn("Laptop");

        when(request.getParameter("categoryId"))
                .thenReturn("-5");

        when(request.getContextPath())
                .thenReturn("/OnlineStore");

        // Act

        controller.doPost(request, response);

        // Assert

        verify(response).sendRedirect(
                "/OnlineStore/admin/products"
                + "?error=Invalid+Category+ID."
        );
    }


    // ==========================================
    // TEST 11: CATEGORY DOES NOT EXIST
    // ==========================================

    @Test
    void testCreateProductWithNonExistingCategory()
            throws Exception {

        // Arrange

        User admin = new User();

        admin.setId(10);
        admin.setRole(Role.ADMIN);

        when(request.getServletPath())
                .thenReturn("/admin/products");

        when(request.getSession(false))
                .thenReturn(session);

        when(session.getAttribute("loggedInUser"))
                .thenReturn(admin);

        when(request.getParameter("action"))
                .thenReturn("create");

        when(request.getParameter("name"))
                .thenReturn("Laptop");

        when(request.getParameter("categoryId"))
                .thenReturn("9999");

        when(request.getParameter("price"))
                .thenReturn("1500.00");

        when(request.getContextPath())
                .thenReturn("/OnlineStore");

        try (MockedConstruction<CategoryDAO> mockedCategories =
                     mockConstruction(
                             CategoryDAO.class,
                             (mock, context) -> {

                                 when(mock.findById(9999))
                                         .thenReturn(null);
                             }
                     )) {

            ProductController controller =
                    new ProductController();

            controller.init();

            // Act

            controller.doPost(request, response);

            // Assert

            verify(response).sendRedirect(
                    "/OnlineStore/admin/products"
                    + "?error=Selected+category+does+not+exist."
            );
        }
    }


    // ==========================================
    // TEST 12: INVALID INITIAL QUANTITY
    // ==========================================

    @Test
    void testCreateProductWithInvalidInitialQuantity()
            throws Exception {

        // Arrange

        User admin = new User();

        admin.setId(10);
        admin.setRole(Role.ADMIN);

        Category category = new Category();

        category.setId(1);

        when(request.getServletPath())
                .thenReturn("/admin/products");

        when(request.getSession(false))
                .thenReturn(session);

        when(session.getAttribute("loggedInUser"))
                .thenReturn(admin);

        when(request.getParameter("action"))
                .thenReturn("create");

        when(request.getParameter("name"))
                .thenReturn("Laptop");

        when(request.getParameter("categoryId"))
                .thenReturn("1");

        when(request.getParameter("price"))
                .thenReturn("1500.00");

        when(request.getParameter("isActive"))
                .thenReturn("true");

        when(request.getParameter("initialQuantity"))
                .thenReturn("-10");

        when(request.getContextPath())
                .thenReturn("/OnlineStore");

        try (MockedConstruction<CategoryDAO> mockedCategories =
                     mockConstruction(
                             CategoryDAO.class,
                             (mock, context) -> {

                                 when(mock.findById(1))
                                         .thenReturn(category);
                             }
                     )) {

            ProductController controller =
                    new ProductController();

            controller.init();

            // Act

            controller.doPost(request, response);

            // Assert

            verify(response).sendRedirect(
                    "/OnlineStore/admin/products"
                    + "?error=Invalid+Initial+quantity."
            );
        }
    }


    // ==========================================
    // TEST 13: DELETE PRODUCT SUCCESSFULLY
    // ==========================================

    @Test
    void testDeleteProductSuccessfully()
            throws Exception {

        // Arrange

        User admin = new User();

        admin.setId(10);
        admin.setRole(Role.ADMIN);

        when(request.getServletPath())
                .thenReturn("/admin/products");

        when(request.getSession(false))
                .thenReturn(session);

        when(session.getAttribute("loggedInUser"))
                .thenReturn(admin);

        when(request.getParameter("action"))
                .thenReturn("delete");

        when(request.getParameter("productId"))
                .thenReturn("15");

        when(request.getContextPath())
                .thenReturn("/OnlineStore");

        try (MockedConstruction<ProductDAO> mockedProducts =
                     mockConstruction(
                             ProductDAO.class,
                             (mock, context) -> {

                                 when(mock.delete(15))
                                         .thenReturn(true);
                             }
                     )) {

            ProductController controller =
                    new ProductController();

            controller.init();

            // Act

            controller.doPost(request, response);

            // Assert

            verify(
                    mockedProducts.constructed().get(0)
            ).delete(15);

            verify(response).sendRedirect(
                    "/OnlineStore/admin/products"
                    + "?message=Product+removed+or+deactivated+successfully."
            );
        }
    }


    // ==========================================
    // TEST 14: DELETE PRODUCT NOT FOUND
    // ==========================================

    @Test
    void testDeleteProductNotFound()
            throws Exception {

        // Arrange

        User admin = new User();

        admin.setId(10);
        admin.setRole(Role.ADMIN);

        when(request.getServletPath())
                .thenReturn("/admin/products");

        when(request.getSession(false))
                .thenReturn(session);

        when(session.getAttribute("loggedInUser"))
                .thenReturn(admin);

        when(request.getParameter("action"))
                .thenReturn("delete");

        when(request.getParameter("productId"))
                .thenReturn("9999");

        when(request.getContextPath())
                .thenReturn("/OnlineStore");

        try (MockedConstruction<ProductDAO> mockedProducts =
                     mockConstruction(
                             ProductDAO.class,
                             (mock, context) -> {

                                 when(mock.delete(9999))
                                         .thenReturn(false);
                             }
                     )) {

            ProductController controller =
                    new ProductController();

            controller.init();

            // Act

            controller.doPost(request, response);

            // Assert

            verify(
                    mockedProducts.constructed().get(0)
            ).delete(9999);

            verify(response).sendRedirect(
                    "/OnlineStore/admin/products"
                    + "?error=Product+not+found."
            );
        }
    }


    // ==========================================
    // TEST 15: DEACTIVATE PRODUCT
    // ==========================================

    @Test
    void testDeactivateProductSuccessfully()
            throws Exception {

        // Arrange

        User admin = new User();

        admin.setId(10);
        admin.setRole(Role.ADMIN);

        Product product = new Product();

        product.setId(15);
        product.setActive(true);

        when(request.getServletPath())
                .thenReturn("/admin/products");

        when(request.getSession(false))
                .thenReturn(session);

        when(session.getAttribute("loggedInUser"))
                .thenReturn(admin);

        when(request.getParameter("action"))
                .thenReturn("toggleActive");

        when(request.getParameter("productId"))
                .thenReturn("15");

        when(request.getContextPath())
                .thenReturn("/OnlineStore");

        try (MockedConstruction<ProductDAO> mockedProducts =
                     mockConstruction(
                             ProductDAO.class,
                             (mock, context) -> {

                                 when(mock.findAllIncludingInactive())
                                         .thenReturn(
                                                 List.of(product)
                                         );

                                 when(mock.setActive(15, false))
                                         .thenReturn(true);
                             }
                     )) {

            ProductController controller =
                    new ProductController();

            controller.init();

            // Act

            controller.doPost(request, response);

            // Assert

            verify(
                    mockedProducts.constructed().get(0)
            ).setActive(15, false);

            verify(response).sendRedirect(
                    "/OnlineStore/admin/products"
                    + "?message=Product+deactivated+successfully."
            );
        }
    }


    // ==========================================
    // TEST 16: ACTIVATE PRODUCT
    // ==========================================

    @Test
    void testActivateProductSuccessfully()
            throws Exception {

        // Arrange

        User admin = new User();

        admin.setId(10);
        admin.setRole(Role.ADMIN);

        Product product = new Product();

        product.setId(15);
        product.setActive(false);

        when(request.getServletPath())
                .thenReturn("/admin/products");

        when(request.getSession(false))
                .thenReturn(session);

        when(session.getAttribute("loggedInUser"))
                .thenReturn(admin);

        when(request.getParameter("action"))
                .thenReturn("toggleActive");

        when(request.getParameter("productId"))
                .thenReturn("15");

        when(request.getContextPath())
                .thenReturn("/OnlineStore");

        try (MockedConstruction<ProductDAO> mockedProducts =
                     mockConstruction(
                             ProductDAO.class,
                             (mock, context) -> {

                                 when(mock.findAllIncludingInactive())
                                         .thenReturn(
                                                 List.of(product)
                                         );

                                 when(mock.setActive(15, true))
                                         .thenReturn(true);
                             }
                     )) {

            ProductController controller =
                    new ProductController();

            controller.init();

            // Act

            controller.doPost(request, response);

            // Assert

            verify(
                    mockedProducts.constructed().get(0)
            ).setActive(15, true);

            verify(response).sendRedirect(
                    "/OnlineStore/admin/products"
                    + "?message=Product+activated+successfully."
            );
        }
    }

}